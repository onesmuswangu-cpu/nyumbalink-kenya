
drop policy if exists move_providers_update_own_profile on public.move_providers;
drop policy if exists move_providers_admin_update on public.move_providers;
create policy move_providers_owner_or_admin_update on public.move_providers
for update to authenticated using (
 owner_user_id=(select auth.uid()) or (select public.is_admin())
) with check (
 owner_user_id=(select auth.uid()) or (select public.is_admin())
);

drop policy if exists move_quotes_provider_update_own on public.move_quotes;
drop policy if exists move_quotes_customer_accept on public.move_quotes;
create policy move_quotes_participant_update on public.move_quotes
for update to authenticated using (
 exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
 or (status='submitted' and exists (select 1 from public.move_requests r where r.id=request_id and r.customer_id=(select auth.uid())))
 or (select public.is_admin())
) with check (
 exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
 or (status='accepted' and exists (select 1 from public.move_requests r where r.id=request_id and r.customer_id=(select auth.uid())))
 or (select public.is_admin())
);

drop policy if exists move_bookings_customer_completion_update on public.move_bookings;
drop policy if exists move_bookings_provider_status_update on public.move_bookings;
drop policy if exists move_bookings_admin_update on public.move_bookings;
create policy move_bookings_participant_update on public.move_bookings
for update to authenticated using (
 (customer_id=(select auth.uid()) and booking_status='awaiting_customer_confirmation')
 or exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
 or (select public.is_admin())
) with check (
 (customer_id=(select auth.uid()) and booking_status in ('completed','disputed'))
 or exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
 or (select public.is_admin())
);

create index if not exists move_disputes_booking_id_idx on public.move_disputes(booking_id);
create index if not exists move_evidence_booking_id_idx on public.move_evidence(booking_id);
create index if not exists move_messages_booking_id_idx on public.move_messages(booking_id);
create index if not exists move_tracking_events_booking_id_idx on public.move_tracking_events(booking_id);
create index if not exists properties_submitted_by_idx on public.properties(submitted_by);
