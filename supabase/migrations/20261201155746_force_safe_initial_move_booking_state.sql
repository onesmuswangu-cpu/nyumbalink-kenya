
create or replace function public.validate_move_booking_insert()
returns trigger
language plpgsql
set search_path to ''
as $function$
declare
  q public.move_quotes%rowtype;
  r public.move_requests%rowtype;
  p public.move_providers%rowtype;
begin
  if new.customer_id is distinct from (select auth.uid()) then
    raise exception 'Booking customer must be the signed-in customer';
  end if;

  select * into q
  from public.move_quotes
  where id = new.quote_id
  for update;

  if not found or q.status <> 'submitted' then
    raise exception 'Quote is no longer available';
  end if;

  select * into r
  from public.move_requests
  where id = new.request_id
  for update;

  if not found
     or r.customer_id <> (select auth.uid())
     or r.id <> q.request_id
     or r.status not in ('open','quoted') then
    raise exception 'This quote does not belong to an open request owned by you';
  end if;

  select * into p
  from public.move_providers
  where id = q.provider_id;

  if not found
     or p.status <> 'verified'
     or not (r.services <@ p.services or 'full_service' = any(p.services)) then
    raise exception 'Provider is not currently eligible for all requested services';
  end if;

  if ('transport' = any(r.services) or 'full_service' = any(r.services))
     and not exists (
       select 1 from public.move_provider_vehicles v
       where v.provider_id = p.id and v.status = 'verified'
     ) then
    raise exception 'Provider must have a verified vehicle for transport or full-service jobs';
  end if;

  -- Financial values always come from the provider's stored quote.
  new.provider_id := q.provider_id;
  new.total_price := q.total_price;
  new.commission_rate := 20.00;
  new.commission_amount := round(q.total_price * 0.20, 2);
  new.provider_amount := q.total_price - new.commission_amount;

  -- A customer cannot mark a new booking paid, confirmed, completed or payable.
  new.payment_status := 'pending';
  new.booking_status := 'awaiting_payment';
  new.payout_status := 'not_ready';
  new.customer_confirmed_at := null;
  new.completion_evidence_submitted_at := null;
  new.created_at := pg_catalog.now();
  new.updated_at := pg_catalog.now();

  return new;
end;
$function$;
