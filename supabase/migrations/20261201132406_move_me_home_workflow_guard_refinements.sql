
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
 update public.move_requests set status='assigned' where id=r.id;
 return v_booking_id;
end;
$$;
revoke all on function public.move_accept_quote(uuid) from public,anon;
grant execute on function public.move_accept_quote(uuid) to authenticated;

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
  if new.booking_status='awaiting_customer_confirmation' then
   if not exists (select 1 from public.move_evidence e where e.booking_id=old.id and e.evidence_phase='after_unloading') then
    raise exception 'After-unloading evidence is required before requesting completion confirmation';
   end if;
   new.completion_evidence_submitted_at := coalesce(new.completion_evidence_submitted_at,now());
  end if;
  return new;
 end if;
 raise exception 'Booking update is not permitted';
end;
$$;
revoke all on function public.guard_move_booking_update() from public,anon,authenticated;
