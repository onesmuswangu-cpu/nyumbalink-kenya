
drop policy if exists move_cancellation_requests_participant_insert on public.move_cancellation_requests;
create policy move_cancellation_requests_participant_insert on public.move_cancellation_requests
for insert to authenticated with check (
 requested_by=(select auth.uid()) and status='pending'
 and travel_cost_deduction=0 and refund_amount=0
 and resolution_notes is null and reviewed_by is null and reviewed_at is null
 and exists (
  select 1 from public.move_bookings b where b.id=booking_id and (
   (requester_type='customer' and b.customer_id=(select auth.uid()))
   or (requester_type='provider' and exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   ))
  )
 )
);
