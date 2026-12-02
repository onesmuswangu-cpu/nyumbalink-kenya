
alter table public.move_refund_records
  alter column cancellation_request_id drop not null,
  add column dispute_id uuid references public.move_disputes(id) on delete restrict;

alter table public.move_refund_records
  add constraint move_refund_records_source_check
  check (
    (cancellation_request_id is not null and dispute_id is null)
    or
    (cancellation_request_id is null and dispute_id is not null)
  );

create unique index move_refund_records_dispute_id_key
  on public.move_refund_records(dispute_id)
  where dispute_id is not null;

create or replace function public.admin_resolve_move_dispute(
  p_dispute_id uuid,
  p_resolution text,
  p_notes text
)
returns boolean
language plpgsql
set search_path = ''
as $function$
declare
  d public.move_disputes%rowtype;
  b public.move_bookings%rowtype;
  v_payment_id uuid;
  v_paid_refunds numeric;
  v_open_refunds numeric;
  v_refund_amount numeric;
begin
  if not coalesce(public.is_admin(), false) then
    raise exception 'Admin access required';
  end if;
  if p_resolution not in ('resolved_customer','resolved_provider','refund_required') then
    raise exception 'Invalid dispute resolution';
  end if;
  if p_notes is null or char_length(btrim(p_notes)) < 10 then
    raise exception 'Resolution notes must be at least 10 characters';
  end if;

  select * into d
  from public.move_disputes
  where id=p_dispute_id and status in ('open','under_review')
  for update;
  if not found then return false; end if;

  select * into b from public.move_bookings where id=d.booking_id for update;
  if not found then raise exception 'Booking not found'; end if;
  if b.payment_status not in ('paid','partially_refunded') then
    raise exception 'Only paid bookings can be resolved through this workflow';
  end if;

  if p_resolution='resolved_provider' then
    if not exists (
      select 1 from public.move_evidence e
      where e.booking_id=b.id and e.evidence_phase='after_unloading'
    ) then
      raise exception 'After-unloading evidence is required before resolving in provider favour';
    end if;
    update public.move_bookings
      set booking_status='completed',payout_status='ready',updated_at=pg_catalog.now()
      where id=b.id;
    update public.move_payout_records
      set payout_status='ready'
      where booking_id=b.id and payout_status='held';
  elsif p_resolution='refund_required' then
    select id into v_payment_id
    from public.move_payment_records
    where booking_id=b.id and payment_status in ('paid','partially_refunded')
    order by created_at desc
    limit 1;
    if v_payment_id is null then
      raise exception 'Verified payment record not found for this dispute';
    end if;

    select coalesce(sum(amount),0) into v_paid_refunds
    from public.move_refund_records
    where booking_id=b.id and refund_status='paid';

    select coalesce(sum(amount),0) into v_open_refunds
    from public.move_refund_records
    where booking_id=b.id and refund_status in ('pending','processing');

    v_refund_amount := b.total_price-v_paid_refunds-v_open_refunds;
    if v_refund_amount <= 0 then
      raise exception 'This booking is already fully refunded or has a refund awaiting processing';
    end if;

    insert into public.move_refund_records(
      cancellation_request_id,dispute_id,booking_id,payment_record_id,
      customer_id,amount,refund_status
    ) values (
      null,d.id,b.id,v_payment_id,b.customer_id,v_refund_amount,'pending'
    );

    update public.move_bookings
      set booking_status='disputed',payout_status='held',updated_at=pg_catalog.now()
      where id=b.id;
    update public.move_payout_records
      set payout_status='held'
      where booking_id=b.id and payout_status<>'paid';
  else
    update public.move_bookings
      set booking_status='disputed',payout_status='held',updated_at=pg_catalog.now()
      where id=b.id;
    update public.move_payout_records
      set payout_status='held'
      where booking_id=b.id and payout_status<>'paid';
  end if;

  update public.move_disputes
    set status=p_resolution,resolution_notes=btrim(p_notes),
        resolved_by=(select auth.uid()),resolved_at=pg_catalog.now()
    where id=d.id;
  return true;
end;
$function$;
