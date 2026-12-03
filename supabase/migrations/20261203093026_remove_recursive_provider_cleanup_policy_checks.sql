-- The earlier policy queried child tables whose own RLS policies consult
-- move_providers, causing recursive RLS evaluation. Keep the owner + pending
-- state predicate here; RESTRICT foreign keys on operational records prevent
-- deleting providers referenced by bookings, quotes, reviews or payouts.
drop policy "move_providers_owner_delete_pending_without_activity" on public.move_providers;
create policy "move_providers_owner_delete_pending_without_activity"
on public.move_providers
for delete
to authenticated
using (
  owner_user_id = (select auth.uid())
  and status = 'pending'
);
