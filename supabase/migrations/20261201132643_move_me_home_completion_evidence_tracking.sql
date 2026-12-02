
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
   new.payout_status := 'ready';
  elsif new.booking_status='disputed' then
   if not exists (select 1 from public.move_disputes d where d.booking_id=old.id and d.opened_by=(select auth.uid()) and d.status in ('open','under_review')) then
    raise exception 'Open a dispute before marking this booking disputed';
   end if;
   new.payout_status := 'held';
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

create or replace function public.guard_move_tracking_event()
returns trigger language plpgsql set search_path = '' as $$
declare v_customer uuid; v_provider_owner uuid; v_booking_status text;
begin
 select b.customer_id,p.owner_user_id,b.booking_status into v_customer,v_provider_owner,v_booking_status
 from public.move_bookings b join public.move_providers p on p.id=b.provider_id where b.id=new.booking_id;
 if not found then raise exception 'Booking not found'; end if;
 if coalesce(public.is_admin(),false) then return new; end if;
 if new.created_by=(select auth.uid()) and v_customer=(select auth.uid())
    and new.event_type='provider_selected' then return new; end if;
 if new.created_by=(select auth.uid()) and v_customer=(select auth.uid())
    and new.event_type='move_completed' and v_booking_status='completed' then return new; end if;
 if new.created_by=(select auth.uid()) and new.event_type='problem_reported' and v_customer=(select auth.uid()) then return new; end if;
 if new.created_by=(select auth.uid()) and new.event_type in ('provider_on_the_way','moving_in_progress','move_completed')
    and v_provider_owner=(select auth.uid()) then return new; end if;
 raise exception 'You are not allowed to create this tracking event';
end;
$$;
revoke all on function public.guard_move_tracking_event() from public,anon,authenticated;

create or replace function public.guard_move_evidence_insert()
returns trigger language plpgsql set search_path = '' as $$
declare b public.move_bookings%rowtype; v_provider_owner uuid;
begin
 select * into b from public.move_bookings where id=new.booking_id;
 if not found then raise exception 'Booking not found'; end if;
 select owner_user_id into v_provider_owner from public.move_providers where id=b.provider_id;
 if new.evidence_phase in ('before_loading','after_unloading') and new.uploaded_by<>v_provider_owner then
  raise exception 'Only the assigned provider can submit standard move evidence';
 end if;
 if new.evidence_phase='before_loading' and b.booking_status not in ('confirmed','provider_en_route','in_progress') then
  raise exception 'Before-loading evidence is not accepted at this booking stage';
 end if;
 if new.evidence_phase='after_unloading' and b.booking_status<>'in_progress' then
  raise exception 'After-unloading evidence can only be submitted while the move is in progress';
 end if;
 if new.evidence_phase='damage_or_missing_item' and new.uploaded_by not in (b.customer_id,v_provider_owner) then
  raise exception 'Only booking participants can submit damage evidence';
 end if;
 return new;
end;
$$;
revoke all on function public.guard_move_evidence_insert() from public,anon,authenticated;
drop trigger if exists guard_move_evidence_insert on public.move_evidence;
create trigger guard_move_evidence_insert before insert on public.move_evidence
for each row execute function public.guard_move_evidence_insert();

create or replace function public.log_move_booking_events()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_event text;
begin
 if tg_op='INSERT' then
  insert into public.move_tracking_events(booking_id,event_type,event_note,created_by)
  values(new.id,'provider_selected','Customer selected a provider quotation',new.customer_id);
  return new;
 end if;
 if new.booking_status is distinct from old.booking_status then
  v_event := case new.booking_status
   when 'provider_en_route' then 'provider_on_the_way'
   when 'in_progress' then 'moving_in_progress'
   when 'awaiting_customer_confirmation' then 'move_completed'
   when 'completed' then 'move_completed'
   when 'disputed' then 'problem_reported'
   else null end;
  if v_event is not null then
   insert into public.move_tracking_events(booking_id,event_type,event_note,created_by)
   values(new.id,v_event,'Booking status changed to '||new.booking_status,auth.uid());
  end if;
 end if;
 return new;
end;
$$;
revoke all on function public.log_move_booking_events() from public,anon,authenticated;
drop trigger if exists log_move_booking_events on public.move_bookings;
create trigger log_move_booking_events after insert or update of booking_status on public.move_bookings
for each row execute function public.log_move_booking_events();
