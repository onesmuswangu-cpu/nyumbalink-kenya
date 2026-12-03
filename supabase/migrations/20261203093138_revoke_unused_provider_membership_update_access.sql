-- Neither table has an UPDATE workflow in the current frontend. Retain only
-- the existing insert/select paths until a separately reviewed membership or
-- staff-assignment edit flow is implemented.
revoke update on table public.move_booking_staff_assignments from authenticated;
drop policy if exists "move_booking_staff_provider_update" on public.move_booking_staff_assignments;

revoke update on table public.move_provider_members from authenticated;
drop policy if exists "move_provider_members_update_company_owner_admin" on public.move_provider_members;
