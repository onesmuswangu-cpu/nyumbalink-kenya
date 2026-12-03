-- Allow a customer to remove exact pickup/destination details from a cancelled
-- request only when no booking exists. This is used to clean up a request that
-- failed during creation/upload; it cannot delete details for an active booking.
create policy "move_private_locations_customer_delete_cancelled_unbooked"
on public.move_request_private_locations
for delete
to authenticated
using (
  customer_id = (select auth.uid())
  and exists (
    select 1
    from public.move_requests r
    where r.id = move_request_private_locations.request_id
      and r.customer_id = (select auth.uid())
      and r.status = 'cancelled'
      and not exists (
        select 1
        from public.move_bookings b
        where b.request_id = r.id
      )
  )
);
