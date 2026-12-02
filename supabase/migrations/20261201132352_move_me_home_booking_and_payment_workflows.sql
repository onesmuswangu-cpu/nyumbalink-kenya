
create or replace function public.guard_move_quote_status()
returns trigger language plpgsql set search_path = '' as $$
begin
 if new.status is distinct from old.status then
  if old.status='submitted' and new.status='withdrawn'
     and exists (select 1 from public.move_providers p where p.id=old.provider_id and p.owner_user_id=(select auth.uid())) then
   return new;
  end if;
  if old.status='submitted' and new.status='accepted'
     and exists (select 1 from public.move_bookings b where b.quote_id=old.id and b.customer_id=(select auth.uid())) then
   return new;
  end if;
  if coalesce(public.is_admin(),false) then return new; end if;
  raise exception 'Quote status transition is not permitted';
 end if;
 return new;
end;
$$;
revoke all on function public.guard_move_quote_status() from public,anon,authenticated;

create or replace function public.guard_move_request_status()
returns trigger language plpgsql set search_path = '' as $$
begin
 if new.status is distinct from old.status then
  if coalesce(public.is_admin(),false) then return new; end if;
  if old.customer_id=(select auth.uid()) and old.status in ('open','quoted') and new.status='cancelled'
     and not exists (select 1 from public.move_bookings b where b.request_id=old.id) then
   return new;
  end if;
  if old.customer_id=(select auth.uid()) and old.status in ('open','quoted') and new.status='assigned'
     and exists (select 1 from public.move_bookings b join public.move_quotes q on q.id=b.quote_id
                 where b.request_id=old.id and q.status='accepted') then
   return new;
  end if;
  raise exception 'Request status transition is not permitted';
 end if;
 return new;
end;
$$;
revoke all on function public.guard_move_request_status() from public,anon,authenticated;
drop trigger if exists guard_move_request_status on public.move_requests;
create trigger guard_move_request_status before update on public.move_requests
for each row execute function public.guard_move_request_status();

create or replace function public.validate_move_booking_insert()
returns trigger language plpgsql set search_path = '' as $$
declare q record; r record;
begin
 if new.customer_id is distinct from (select auth.uid()) then
  raise exception 'Booking customer must be the signed-in customer';
 end if;
 select * into q from public.move_quotes where id=new.quote_id for update;
 if not found or q.status <> 'submitted' then raise exception 'Quote is no longer available'; end if;
 select * into r from public.move_requests where id=new.request_id for update;
 if not found or r.customer_id <> (select auth.uid()) or r.id <> q.request_id or r.status not in ('open','quoted') then
  raise exception 'This quote does not belong to an open request owned by you';
 end if;
 if not exists (select 1 from public.move_providers p where p.id=q.provider_id and p.status='verified') then
  raise exception 'Provider is not currently verified';
 end if;
 new.provider_id := q.provider_id;
 new.total_price := q.total_price;
 new.commission_rate := 20.00;
 new.commission_amount := round(q.total_price * 0.20,2);
 new.provider_amount := q.total_price - new.commission_amount;
 return new;
end;
$$;
revoke all on function public.validate_move_booking_insert() from public,anon,authenticated;
drop trigger if exists validate_move_booking_insert on public.move_bookings;
create trigger validate_move_booking_insert before insert on public.move_bookings
for each row execute function public.validate_move_booking_insert();

create or replace function public.guard_move_booking_update()
returns trigger language plpgsql set search_path = '' as $$
declare is_admin_user boolean := coalesce(public.is_admin(),false);
declare is_provider_user boolean := exists (select 1 from public.move_providers p where p.id=old.provider_id and p.owner_user_id=(select auth.uid()));
begin
 if is_admin_user then return new; end if;
 if new.request_id is distinct from old.request_id
    or new.quote_id is distinct from old.quote_id
    or new.customer_id is distinct from old.customer_id
    or new.provider_id is distinct from old.provider_id
    or new.total_price is distinct from old.total_price
    or new.commission_rate is distinct from old.commission_rate
    or new.commission_amount is distinct from old.commission_amount
    or new.provider_amount is distinct from old.provider_amount
    or new.payment_status is distinct from old.payment_status
    or new.payout_status is distinct from old.payout_status then
  raise exception 'Booking financial and ownership fields are protected';
 end if;
 if old.customer_id=(select auth.uid()) then
  if old.booking_status <> 'awaiting_customer_confirmation' or new.booking_status not in ('completed','disputed') then
   raise exception 'Customer completion action is not permitted at this stage';
  end if;
  if old.payment_status <> 'paid' then raise exception 'Payment must be verified before completion'; end if;
  if new.booking_status='completed' then
   if not exists (select 1 from public.move_evidence e where e.booking_id=old.id and e.evidence_phase='after_unloading') then
    raise exception 'Provider completion evidence is required before confirmation';
   end if;
   new.customer_confirmed_at := coalesce(new.customer_confirmed_at,now());
  elsif new.booking_status='disputed' then
   if not exists (select 1 from public.move_disputes d where d.booking_id=old.id and d.opened_by=(select auth.uid()) and d.status in ('open','under_review')) then
    raise exception 'Open a dispute before marking this booking disputed';
   end if;
  end if;
  return new;
 end if;
 if is_provider_user then
  if old.payment_status <> 'paid' then raise exception 'Customer payment must be verified first'; end if;
  if not (
   (old.booking_status='confirmed' and new.booking_status='provider_en_route') or
   (old.booking_status='provider_en_route' and new.booking_status='in_progress') or
   (old.booking_status='in_progress' and new.booking_status='awaiting_customer_confirmation')
  ) then raise exception 'Provider booking status transition is not permitted'; end if;
  return new;
 end if;
 raise exception 'Booking update is not permitted';
end;
$$;
revoke all on function public.guard_move_booking_update() from public,anon,authenticated;
drop trigger if exists guard_move_booking_update on public.move_bookings;
create trigger guard_move_booking_update before update on public.move_bookings
for each row execute function public.guard_move_booking_update();

create or replace function public.move_accept_quote(p_quote_id uuid)
returns uuid language plpgsql security invoker set search_path = '' as $$
declare q public.move_quotes%rowtype; r public.move_requests%rowtype; v_booking_id uuid;
begin
 if (select auth.uid()) is null then raise exception 'Sign in required'; end if;
 select * into q from public.move_quotes where id=p_quote_id for update;
 if not found or q.status <> 'submitted' then raise exception 'Quote is no longer available'; end if;
 select * into r from public.move_requests where id=q.request_id for update;
 if not found or r.customer_id <> (select auth.uid()) or r.status not in ('open','quoted') then
  raise exception 'This request cannot accept a quote';
 end if;
 insert into public.move_bookings(request_id,quote_id,customer_id,provider_id,total_price,commission_rate,commission_amount,provider_amount)
 values(r.id,q.id,r.customer_id,q.provider_id,q.total_price,20.00,round(q.total_price*0.20,2),q.total_price-round(q.total_price*0.20,2))
 returning id into v_booking_id;
 update public.move_quotes set status='accepted' where id=q.id;
 update public.move_requests set status='assigned',updated_at=now() where id=r.id;
 return v_booking_id;
end;
$$;
revoke all on function public.move_accept_quote(uuid) from public,anon;
grant execute on function public.move_accept_quote(uuid) to authenticated;

create or replace function public.move_submit_payment_reference(p_booking_id uuid,p_provider text,p_reference text)
returns uuid language plpgsql security invoker set search_path = '' as $$
declare b public.move_bookings%rowtype; v_id uuid;
begin
 if (select auth.uid()) is null then raise exception 'Sign in required'; end if;
 select * into b from public.move_bookings where id=p_booking_id for update;
 if not found or b.customer_id <> (select auth.uid()) then raise exception 'Booking not found'; end if;
 if b.booking_status <> 'awaiting_payment' or b.payment_status not in ('pending','failed') then
  raise exception 'This booking is not awaiting payment';
 end if;
 if char_length(btrim(coalesce(p_provider,''))) < 2 or char_length(btrim(coalesce(p_reference,''))) < 5 then
  raise exception 'Enter a valid payment provider and transaction reference';
 end if;
 insert into public.move_payment_records(booking_id,amount,payment_provider,provider_reference,payment_status)
 values(b.id,b.total_price,btrim(p_provider),btrim(p_reference),'processing')
 returning id into v_id;
 return v_id;
end;
$$;
revoke all on function public.move_submit_payment_reference(uuid,text,text) from public,anon;
grant execute on function public.move_submit_payment_reference(uuid,text,text) to authenticated;

create or replace function public.on_move_payment_verified()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
 if new.payment_status='paid' and old.payment_status is distinct from 'paid' then
  update public.move_bookings
    set payment_status='paid',booking_status='confirmed',updated_at=now()
    where id=new.booking_id and payment_status in ('pending','processing','failed');
  insert into public.move_tracking_events(booking_id,event_type,event_note,created_by)
  select new.booking_id,'payment_confirmed','Customer payment verified by KAA NAMI',new.verified_by
  where new.verified_by is not null;
 end if;
 return new;
end;
$$;
revoke all on function public.on_move_payment_verified() from public,anon,authenticated;
drop trigger if exists on_move_payment_verified on public.move_payment_records;
create trigger on_move_payment_verified after update of payment_status on public.move_payment_records
for each row execute function public.on_move_payment_verified();

create or replace function public.validate_move_payout_insert()
returns trigger language plpgsql set search_path = '' as $$
declare b public.move_bookings%rowtype;
begin
 select * into b from public.move_bookings where id=new.booking_id;
 if not found or b.booking_status <> 'completed' or b.payment_status <> 'paid' then
  raise exception 'Only paid and customer-confirmed bookings can be paid out';
 end if;
 if new.provider_id <> b.provider_id or new.gross_amount <> b.total_price
    or new.commission_rate <> 20.00
    or new.commission_amount <> round(b.total_price*0.20,2)
    or new.net_amount <> b.total_price-round(b.total_price*0.20,2) then
  raise exception 'Payout amounts must match the approved 20 percent commission split';
 end if;
 return new;
end;
$$;
revoke all on function public.validate_move_payout_insert() from public,anon,authenticated;
drop trigger if exists validate_move_payout_insert on public.move_payout_records;
create trigger validate_move_payout_insert before insert on public.move_payout_records
for each row execute function public.validate_move_payout_insert();

drop policy if exists move_requests_customer_update on public.move_requests;
create policy move_requests_customer_update on public.move_requests
for update to authenticated using (customer_id=(select auth.uid()) and status in ('draft','open','quoted'))
with check (customer_id=(select auth.uid()) and status in ('draft','open','quoted','assigned','cancelled'));
drop policy if exists move_quotes_customer_accept on public.move_quotes;
create policy move_quotes_customer_accept on public.move_quotes
for update to authenticated using (
 status='submitted' and exists (select 1 from public.move_requests r where r.id=request_id and r.customer_id=(select auth.uid()))
) with check (
 status='accepted' and exists (select 1 from public.move_requests r where r.id=request_id and r.customer_id=(select auth.uid()))
);
drop policy if exists move_bookings_provider_status_update on public.move_bookings;
create policy move_bookings_provider_status_update on public.move_bookings
for update to authenticated using (
 exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
) with check (
 exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
);
drop policy if exists move_bookings_admin_update on public.move_bookings;
create policy move_bookings_admin_update on public.move_bookings
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

drop policy if exists move_payments_admin_only on public.move_payment_records;
create policy move_payments_admin_read on public.move_payment_records
for select to authenticated using (
 (select public.is_admin()) or exists (select 1 from public.move_bookings b where b.id=booking_id and b.customer_id=(select auth.uid()))
);
create policy move_payments_customer_insert_processing on public.move_payment_records
for insert to authenticated with check (
 payment_status='processing' and exists (
  select 1 from public.move_bookings b where b.id=booking_id and b.customer_id=(select auth.uid())
   and b.total_price=amount and b.booking_status='awaiting_payment'
 )
);
create policy move_payments_admin_update on public.move_payment_records
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

create policy move_payout_records_admin_insert on public.move_payout_records
for insert to authenticated with check ((select public.is_admin()));

grant insert on public.move_bookings to authenticated;
grant update (booking_status,customer_confirmed_at,payment_status,payout_status) on public.move_bookings to authenticated;
grant update (status) on public.move_requests to authenticated;
grant update (status) on public.move_quotes to authenticated;
grant select,insert on public.move_payment_records to authenticated;
grant update (payment_status,verified_at,verified_by) on public.move_payment_records to authenticated;
grant insert,select on public.move_payout_records to authenticated;

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('move-request-photos','move-request-photos',false,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;

create policy move_request_photos_upload_own on storage.objects
for insert to authenticated with check (
 bucket_id='move-request-photos' and (storage.foldername(name))[1]=(select auth.uid())::text
);
create policy move_request_photos_read_customer_or_paid_provider on storage.objects
for select to authenticated using (
 bucket_id='move-request-photos' and (
  (storage.foldername(name))[1]=(select auth.uid())::text or (select public.is_admin()) or exists (
   select 1 from public.move_bookings b join public.move_providers p on p.id=b.provider_id
   where b.request_id=(storage.foldername(name))[2]::uuid
    and p.owner_user_id=(select auth.uid()) and b.payment_status='paid'
  )
 )
);
