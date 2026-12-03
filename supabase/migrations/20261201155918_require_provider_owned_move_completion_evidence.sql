
drop policy if exists move_evidence_booking_participant_insert on public.move_evidence;

create policy move_evidence_booking_participant_insert
on public.move_evidence
for insert
to authenticated
with check (
  uploaded_by = (select auth.uid())
  and exists (
    select 1
    from public.move_bookings b
    where b.id = move_evidence.booking_id
      and (
        (
          b.customer_id = (select auth.uid())
          and move_evidence.evidence_phase in ('damage_or_missing_item','travel_cost_receipt')
        )
        or exists (
          select 1
          from public.move_providers p
          where p.id = b.provider_id
            and p.owner_user_id = (select auth.uid())
        )
      )
  )
);

create or replace function public.guard_move_booking_update()
returns trigger
language plpgsql
set search_path to ''
as $function$
declare
  is_admin_user boolean := coalesce(public.is_admin(), false);
  is_provider_user boolean := exists (
    select 1
    from public.move_providers p
    where p.id = old.provider_id
      and p.owner_user_id = (select auth.uid())
  );
begin
  if is_admin_user then
    return new;
  end if;

  if new.id is distinct from old.id
     or new.request_id is distinct from old.request_id
     or new.quote_id is distinct from old.quote_id
     or new.customer_id is distinct from old.customer_id
     or new.provider_id is distinct from old.provider_id
     or new.total_price is distinct from old.total_price
     or new.commission_rate is distinct from old.commission_rate
     or new.commission_amount is distinct from old.commission_amount
     or new.provider_amount is distinct from old.provider_amount
     or new.payment_status is distinct from old.payment_status
     or new.payout_status is distinct from old.payout_status
     or new.created_at is distinct from old.created_at then
    raise exception 'Booking financial, identity and ownership fields are protected';
  end if;

  if old.customer_id = (select auth.uid()) then
    if new.completion_evidence_submitted_at is distinct from old.completion_evidence_submitted_at then
      raise exception 'Only the provider can submit completion evidence';
    end if;
    if old.booking_status <> 'awaiting_customer_confirmation'
       or new.booking_status not in ('completed','disputed') then
      raise exception 'Customer completion action is not permitted at this stage';
    end if;
    if old.payment_status <> 'paid' then
      raise exception 'Payment must be verified before completion';
    end if;
    if new.booking_status = 'completed' then
      if not exists (
        select 1
        from public.move_evidence e
        join public.move_providers p on p.id = old.provider_id
        where e.booking_id = old.id
          and e.evidence_phase = 'after_unloading'
          and e.uploaded_by = p.owner_user_id
      ) then
        raise exception 'Verified provider after-unloading evidence is required before customer confirmation';
      end if;
      new.customer_confirmed_at := coalesce(old.customer_confirmed_at, pg_catalog.now());
      new.payout_status := 'ready';
    elsif new.booking_status = 'disputed' then
      if not exists (
        select 1 from public.move_disputes d
        where d.booking_id = old.id
          and d.opened_by = (select auth.uid())
          and d.status in ('open','under_review')
      ) then
        raise exception 'Open a dispute before marking this booking disputed';
      end if;
      new.customer_confirmed_at := old.customer_confirmed_at;
      new.payout_status := 'held';
    end if;
    return new;
  end if;

  if is_provider_user then
    if new.customer_confirmed_at is distinct from old.customer_confirmed_at then
      raise exception 'Only the customer can confirm completion';
    end if;
    if old.payment_status <> 'paid' then
      raise exception 'Customer payment must be verified first';
    end if;
    if not (
      (old.booking_status='confirmed' and new.booking_status='provider_en_route')
      or (old.booking_status='provider_en_route' and new.booking_status='in_progress')
      or (old.booking_status='in_progress' and new.booking_status='awaiting_customer_confirmation')
    ) then
      raise exception 'Provider booking status transition is not permitted';
    end if;
    if new.booking_status='awaiting_customer_confirmation' then
      if not exists (
        select 1
        from public.move_evidence e
        where e.booking_id=old.id
          and e.evidence_phase='after_unloading'
          and e.uploaded_by=(select auth.uid())
      ) then
        raise exception 'Provider after-unloading evidence is required before requesting customer confirmation';
      end if;
      new.completion_evidence_submitted_at := coalesce(old.completion_evidence_submitted_at, pg_catalog.now());
    elsif new.completion_evidence_submitted_at is distinct from old.completion_evidence_submitted_at then
      raise exception 'Completion evidence timestamp is managed by KAA NAMI';
    end if;
    return new;
  end if;

  raise exception 'Booking update is not permitted';
end;
$function$;
