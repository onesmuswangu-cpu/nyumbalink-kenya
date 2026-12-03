
drop policy if exists move_booking_staff_provider_insert on public.move_booking_staff_assignments;
create policy move_booking_staff_provider_insert on public.move_booking_staff_assignments
for insert to authenticated with check (
 assigned_by=(select auth.uid())
 and exists (
  select 1 from public.move_providers p
  where p.id=move_booking_staff_assignments.provider_id
    and p.owner_user_id=(select auth.uid()) and p.provider_type='company'
 )
 and exists (
  select 1 from public.move_bookings b
  where b.id=move_booking_staff_assignments.booking_id
    and b.provider_id=move_booking_staff_assignments.provider_id
    and b.booking_status in ('confirmed','provider_en_route','in_progress')
 )
 and exists (
  select 1 from public.move_provider_staff s
  where s.id=move_booking_staff_assignments.staff_id
    and s.provider_id=move_booking_staff_assignments.provider_id
    and s.status='verified'
 )
);
