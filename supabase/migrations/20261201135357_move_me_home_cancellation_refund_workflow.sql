
alter table public.move_bookings drop constraint if exists move_bookings_payment_status_check;
alter table public.move_bookings add constraint move_bookings_payment_status_check check (payment_status in ('pending','processing','paid','partially_refunded','failed','refunded'));
alter table public.move_payment_records drop constraint if exists move_payment_records_payment_status_check;
alter table public.move_payment_records add constraint move_payment_records_payment_status_check check (payment_status in ('pending','processing','paid','partially_refunded','failed','refunded'));
alter table public.move_evidence drop constraint if exists move_evidence_evidence_phase_check;
alter table public.move_evidence add constraint move_evidence_evidence_phase_check check (evidence_phase in ('before_loading','after_unloading','damage_or_missing_item','travel_cost_receipt','other'));

create table if not exists public.move_cancellation_requests (
 id uuid primary key default gen_random_uuid(),
 booking_id uuid not null references public.move_bookings(id) on delete restrict,
 requested_by uuid not null references public.profiles(id) on delete restrict,
 requester_type text not null check (requester_type in ('customer','provider')),
 reason text not null check (char_length(btrim(reason)) between 10 and 2000),
 status text not null default 'pending' check (status in ('pending','approved','rejected')),
 travel_cost_deduction numeric(12,2) not null default 0 check (travel_cost_deduction>=0),
 refund_amount numeric(12,2) not null default 0 check (refund_amount>=0),
 resolution_notes text,
 reviewed_by uuid references public.profiles(id),
 reviewed_at timestamptz,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create unique index if not exists move_cancellation_one_pending_per_booking_idx on public.move_cancellation_requests(booking_id) where status='pending';
create index if not exists move_cancellation_requests_booking_idx on public.move_cancellation_requests(booking_id,status);

create table if not exists public.move_refund_records (
 id uuid primary key default gen_random_uuid(),
 cancellation_request_id uuid not null unique references public.move_cancellation_requests(id) on delete restrict,
 booking_id uuid not null references public.move_bookings(id) on delete restrict,
 payment_record_id uuid not null references public.move_payment_records(id) on delete restrict,
 customer_id uuid not null references public.profiles(id) on delete restrict,
 amount numeric(12,2) not null check (amount>0),
 refund_status text not null default 'pending' check (refund_status in ('pending','processing','paid','failed')),
 refund_reference text,
 processed_by uuid references public.profiles(id),
 processed_at timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists move_refund_records_customer_idx on public.move_refund_records(customer_id,refund_status);
create index if not exists move_refund_records_booking_idx on public.move_refund_records(booking_id);

create table if not exists public.move_cancellation_compensation_records (
 id uuid primary key default gen_random_uuid(),
 cancellation_request_id uuid not null unique references public.move_cancellation_requests(id) on delete restrict,
 booking_id uuid not null references public.move_bookings(id) on delete restrict,
 provider_id uuid not null references public.move_providers(id) on delete restrict,
 amount numeric(12,2) not null check (amount>0),
 payout_method text check (payout_method in ('mpesa','bank_transfer')),
 payout_status text not null default 'pending' check (payout_status in ('pending','processing','paid','failed')),
 payout_reference text,
 processed_by uuid references public.profiles(id),
 processed_at timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists move_cancel_comp_provider_idx on public.move_cancellation_compensation_records(provider_id,payout_status);
create index if not exists move_cancel_comp_booking_idx on public.move_cancellation_compensation_records(booking_id);

alter table public.move_cancellation_requests enable row level security;
alter table public.move_refund_records enable row level security;
alter table public.move_cancellation_compensation_records enable row level security;

create policy move_cancellation_requests_participant_read on public.move_cancellation_requests
for select to authenticated using (
 (select public.is_admin()) or exists (
  select 1 from public.move_bookings b where b.id=booking_id and (
   b.customer_id=(select auth.uid()) or exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   )
  )
 )
);
create policy move_cancellation_requests_participant_insert on public.move_cancellation_requests
for insert to authenticated with check (
 requested_by=(select auth.uid()) and status='pending'
 and exists (
  select 1 from public.move_bookings b where b.id=booking_id and (
   (requester_type='customer' and b.customer_id=(select auth.uid()))
   or (requester_type='provider' and exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   ))
  )
 )
);
create policy move_cancellation_requests_admin_update on public.move_cancellation_requests
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

create policy move_refund_records_customer_admin_read on public.move_refund_records
for select to authenticated using (customer_id=(select auth.uid()) or (select public.is_admin()));
create policy move_refund_records_admin_insert on public.move_refund_records
for insert to authenticated with check ((select public.is_admin()));
create policy move_refund_records_admin_update on public.move_refund_records
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

create policy move_cancellation_comp_provider_admin_read on public.move_cancellation_compensation_records
for select to authenticated using (
 (select public.is_admin()) or exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
);
create policy move_cancellation_comp_admin_insert on public.move_cancellation_compensation_records
for insert to authenticated with check ((select public.is_admin()));
create policy move_cancellation_comp_admin_update on public.move_cancellation_compensation_records
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

create or replace function public.guard_move_cancellation_admin_updates()
returns trigger language plpgsql set search_path = '' as $function$
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Only KAA NAMI administrators can review cancellations or refunds'; end if;
 return new;
end;
$function$;
revoke all on function public.guard_move_cancellation_admin_updates() from public,anon,authenticated;
create trigger guard_move_cancellation_request_update before update on public.move_cancellation_requests
for each row execute function public.guard_move_cancellation_admin_updates();
create trigger guard_move_refund_record_update before update on public.move_refund_records
for each row execute function public.guard_move_cancellation_admin_updates();
create trigger guard_move_cancellation_comp_update before update on public.move_cancellation_compensation_records
for each row execute function public.guard_move_cancellation_admin_updates();

create or replace function public.guard_move_evidence_insert()
returns trigger language plpgsql set search_path = '' as $function$
declare b public.move_bookings%rowtype; v_provider_owner uuid;
begin
 select * into b from public.move_bookings where id=new.booking_id;
 if not found then raise exception 'Booking not found'; end if;
 select owner_user_id into v_provider_owner from public.move_providers where id=b.provider_id;
 if new.evidence_phase in ('before_loading','after_unloading','travel_cost_receipt') and new.uploaded_by<>v_provider_owner then
  raise exception 'Only the assigned provider can submit provider evidence';
 end if;
 if new.evidence_phase='before_loading' and b.booking_status not in ('confirmed','provider_en_route','in_progress') then
  raise exception 'Before-loading evidence is not accepted at this booking stage';
 end if;
 if new.evidence_phase='after_unloading' and b.booking_status<>'in_progress' then
  raise exception 'After-unloading evidence can only be submitted while the move is in progress';
 end if;
 if new.evidence_phase='travel_cost_receipt' and b.booking_status not in ('provider_en_route','in_progress') then
  raise exception 'Travel-cost receipts can only be uploaded after the provider has departed';
 end if;
 if new.evidence_phase='damage_or_missing_item' and new.uploaded_by not in (b.customer_id,v_provider_owner) then
  raise exception 'Only booking participants can submit damage evidence';
 end if;
 return new;
end;
$function$;
revoke all on function public.guard_move_evidence_insert() from public,anon,authenticated;

create or replace function public.request_move_cancellation(p_booking_id uuid,p_reason text)
returns uuid language plpgsql security invoker set search_path = '' as $function$
declare b public.move_bookings%rowtype; v_type text; v_id uuid;
begin
 if (select auth.uid()) is null then raise exception 'Sign in required'; end if;
 if p_reason is null or char_length(btrim(p_reason))<10 or char_length(btrim(p_reason))>2000 then raise exception 'Explain the cancellation reason (10–2000 characters)'; end if;
 select * into b from public.move_bookings where id=p_booking_id for update;
 if not found then raise exception 'Booking not found'; end if;
 if b.booking_status not in ('awaiting_payment','confirmed','provider_en_route','in_progress') then
  raise exception 'This booking can no longer be cancelled through this process';
 end if;
 if b.payment_status='processing' then raise exception 'Payment is being verified. Contact KAA NAMI support before requesting cancellation'; end if;
 if b.customer_id=(select auth.uid()) then v_type:='customer';
 elsif exists(select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())) then v_type:='provider';
 else raise exception 'Only the booking customer or assigned provider can request cancellation'; end if;
 select id into v_id from public.move_cancellation_requests where booking_id=b.id and status='pending' limit 1;
 if v_id is not null then return v_id; end if;
 insert into public.move_cancellation_requests(booking_id,requested_by,requester_type,reason,status)
 values(b.id,(select auth.uid()),v_type,btrim(p_reason),'pending') returning id into v_id;
 return v_id;
end;
$function$;
revoke all on function public.request_move_cancellation(uuid,text) from public,anon;
grant execute on function public.request_move_cancellation(uuid,text) to authenticated;

create or replace function public.admin_resolve_move_cancellation(
 p_request_id uuid,
 p_decision text,
 p_travel_cost_deduction numeric,
 p_notes text
)
returns boolean language plpgsql security invoker set search_path = '' as $function$
declare c public.move_cancellation_requests%rowtype; b public.move_bookings%rowtype; v_refund numeric; v_payment_id uuid;
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Admin access required'; end if;
 if p_decision not in ('approve','reject') then raise exception 'Invalid cancellation decision'; end if;
 if p_notes is null or char_length(btrim(p_notes))<10 then raise exception 'Resolution notes must be at least 10 characters'; end if;
 select * into c from public.move_cancellation_requests where id=p_request_id and status='pending' for update;
 if not found then return false; end if;
 select * into b from public.move_bookings where id=c.booking_id for update;
 if not found then raise exception 'Booking not found'; end if;
 if p_decision='reject' then
  update public.move_cancellation_requests set status='rejected',resolution_notes=btrim(p_notes),reviewed_by=(select auth.uid()),reviewed_at=now(),updated_at=now() where id=c.id;
  return true;
 end if;
 if coalesce(p_travel_cost_deduction,0)<0 or coalesce(p_travel_cost_deduction,0)>b.total_price then raise exception 'Invalid travel-cost deduction'; end if;
 if c.requester_type='provider' and coalesce(p_travel_cost_deduction,0)<>0 then raise exception 'Provider cancellation must result in a full customer refund'; end if;
 if c.requester_type='customer' and b.booking_status in ('awaiting_payment','confirmed') and coalesce(p_travel_cost_deduction,0)<>0 then raise exception 'Cancellation before provider departure must be fully refunded'; end if;
 if c.requester_type='customer' and b.booking_status in ('provider_en_route','in_progress') and coalesce(p_travel_cost_deduction,0)>0 then
  if b.payment_status<>'paid' then raise exception 'Travel costs cannot be deducted from an unpaid booking'; end if;
  if not exists(select 1 from public.move_evidence e where e.booking_id=b.id and e.evidence_phase='travel_cost_receipt' and e.uploaded_by in (select p.owner_user_id from public.move_providers p where p.id=b.provider_id)) then
   raise exception 'A provider travel-cost receipt is required before deducting travel costs';
  end if;
 end if;
 if b.payment_status='processing' then raise exception 'Resolve payment verification before approving cancellation'; end if;
 v_refund:=case when b.payment_status='paid' then b.total_price-coalesce(p_travel_cost_deduction,0) else 0 end;
 if b.payment_status='paid' and v_refund>0 then
  select id into v_payment_id from public.move_payment_records where booking_id=b.id and payment_status='paid' order by created_at desc limit 1;
  if v_payment_id is null then raise exception 'Verified payment record not found'; end if;
  insert into public.move_refund_records(cancellation_request_id,booking_id,payment_record_id,customer_id,amount,refund_status)
  values(c.id,b.id,v_payment_id,b.customer_id,v_refund,'pending');
 end if;
 if b.payment_status='paid' and coalesce(p_travel_cost_deduction,0)>0 then
  insert into public.move_cancellation_compensation_records(cancellation_request_id,booking_id,provider_id,amount,payout_status)
  values(c.id,b.id,b.provider_id,p_travel_cost_deduction,'pending');
 end if;
 update public.move_bookings set booking_status='cancelled',payout_status='held',updated_at=now() where id=b.id;
 update public.move_requests set status='cancelled',updated_at=now() where id=b.request_id;
 update public.move_payout_records set payout_status='held' where booking_id=b.id and payout_status<>'paid';
 update public.move_cancellation_requests
 set status='approved',travel_cost_deduction=coalesce(p_travel_cost_deduction,0),refund_amount=v_refund,
     resolution_notes=btrim(p_notes),reviewed_by=(select auth.uid()),reviewed_at=now(),updated_at=now()
 where id=c.id;
 return true;
end;
$function$;
revoke all on function public.admin_resolve_move_cancellation(uuid,text,numeric,text) from public,anon;
grant execute on function public.admin_resolve_move_cancellation(uuid,text,numeric,text) to authenticated;

create or replace function public.admin_mark_move_refund_paid(p_refund_id uuid,p_reference text)
returns boolean language plpgsql security invoker set search_path = '' as $function$
declare r public.move_refund_records%rowtype; v_total numeric; v_refunded numeric; v_status text;
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Admin access required'; end if;
 if p_reference is null or char_length(btrim(p_reference))<5 then raise exception 'Enter the actual refund transaction reference'; end if;
 select * into r from public.move_refund_records where id=p_refund_id and refund_status in ('pending','processing') for update;
 if not found then return false; end if;
 update public.move_refund_records set refund_status='paid',refund_reference=btrim(p_reference),processed_by=(select auth.uid()),processed_at=now() where id=r.id;
 select total_price into v_total from public.move_bookings where id=r.booking_id;
 select coalesce(sum(amount),0) into v_refunded from public.move_refund_records where booking_id=r.booking_id and refund_status='paid';
 v_status:=case when v_refunded>=v_total then 'refunded' else 'partially_refunded' end;
 update public.move_payment_records set payment_status=v_status where booking_id=r.booking_id and payment_status in ('paid','partially_refunded');
 update public.move_bookings set payment_status=v_status,payout_status='held',updated_at=now() where id=r.booking_id;
 return true;
end;
$function$;
revoke all on function public.admin_mark_move_refund_paid(uuid,text) from public,anon;
grant execute on function public.admin_mark_move_refund_paid(uuid,text) to authenticated;

create or replace function public.admin_mark_move_cancellation_compensation_paid(p_compensation_id uuid,p_method text,p_reference text)
returns boolean language plpgsql security invoker set search_path = '' as $function$
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Admin access required'; end if;
 if p_method not in ('mpesa','bank_transfer') then raise exception 'Invalid payout method'; end if;
 if p_reference is null or char_length(btrim(p_reference))<5 then raise exception 'Enter the actual compensation payout reference'; end if;
 update public.move_cancellation_compensation_records
 set payout_status='paid',payout_method=p_method,payout_reference=btrim(p_reference),processed_by=(select auth.uid()),processed_at=now()
 where id=p_compensation_id and payout_status in ('pending','processing');
 return found;
end;
$function$;
revoke all on function public.admin_mark_move_cancellation_compensation_paid(uuid,text,text) from public,anon;
grant execute on function public.admin_mark_move_cancellation_compensation_paid(uuid,text,text) to authenticated;

revoke all on public.move_cancellation_requests,public.move_refund_records,public.move_cancellation_compensation_records from anon,authenticated;
grant select,insert on public.move_cancellation_requests to authenticated;
grant update (status,travel_cost_deduction,refund_amount,resolution_notes,reviewed_by,reviewed_at,updated_at) on public.move_cancellation_requests to authenticated;
grant select,insert on public.move_refund_records to authenticated;
grant update (refund_status,refund_reference,processed_by,processed_at) on public.move_refund_records to authenticated;
grant select,insert on public.move_cancellation_compensation_records to authenticated;
grant update (payout_status,payout_method,payout_reference,processed_by,processed_at) on public.move_cancellation_compensation_records to authenticated;
