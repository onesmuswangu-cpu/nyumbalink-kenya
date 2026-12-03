-- Let an owner remove their own pending provider application only while it
-- has no booking, quote, review, payout or staff assignment. Cascading FKs
-- remove application-only verification, staff, vehicle and payout-preference
-- rows; operational records block deletion both here and at the FK layer.
create policy "move_providers_owner_delete_pending_without_activity"
on public.move_providers
for delete
to authenticated
using (
  owner_user_id = (select auth.uid())
  and status = 'pending'
  and not exists (select 1 from public.move_bookings b where b.provider_id = move_providers.id)
  and not exists (select 1 from public.move_quotes q where q.provider_id = move_providers.id)
  and not exists (select 1 from public.move_reviews r where r.provider_id = move_providers.id)
  and not exists (select 1 from public.move_payout_records p where p.provider_id = move_providers.id)
  and not exists (select 1 from public.move_booking_staff_assignments a where a.provider_id = move_providers.id)
  and not exists (select 1 from public.move_cancellation_compensation_records c where c.provider_id = move_providers.id)
);
grant delete on table public.move_providers to authenticated;
