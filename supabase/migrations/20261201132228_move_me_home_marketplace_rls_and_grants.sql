
do $$
declare t text;
begin
 foreach t in array array[
 'move_providers','move_provider_verification','move_provider_members','move_provider_vehicles',
 'move_requests','move_request_private_locations','move_quotes','move_bookings','move_messages',
 'move_tracking_events','move_evidence','move_reviews','move_disputes','move_payment_records',
 'move_payout_accounts','move_payout_records'
 ] loop
   execute format('alter table public.%I enable row level security',t);
 end loop;
end $$;

create policy move_providers_read_verified_or_owner on public.move_providers
for select to authenticated using (status='verified' or owner_user_id=(select auth.uid()) or (select public.is_admin()));
create policy move_providers_insert_own_pending on public.move_providers
for insert to authenticated with check (owner_user_id=(select auth.uid()) and status='pending');
create policy move_providers_update_own_profile on public.move_providers
for update to authenticated using (owner_user_id=(select auth.uid()))
with check (owner_user_id=(select auth.uid()));
create policy move_providers_admin_update on public.move_providers
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

create policy move_provider_verification_read_owner_admin on public.move_provider_verification
for select to authenticated using (submitted_by=(select auth.uid()) or (select public.is_admin()));
create policy move_provider_verification_insert_owner on public.move_provider_verification
for insert to authenticated with check (
 submitted_by=(select auth.uid()) and exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
);
create policy move_provider_verification_admin_update on public.move_provider_verification
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

create policy move_provider_members_read_self_owner_admin on public.move_provider_members
for select to authenticated using (
 user_id=(select auth.uid()) or
 exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())) or
 (select public.is_admin())
);
create policy move_provider_members_insert_company_owner on public.move_provider_members
for insert to authenticated with check (
 member_role in ('manager','driver','worker') and exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()) and p.provider_type='company'
 )
);
create policy move_provider_members_update_company_owner_admin on public.move_provider_members
for update to authenticated using (
 (select public.is_admin()) or exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
) with check (
 (select public.is_admin()) or exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
);

create policy move_provider_vehicles_owner_admin on public.move_provider_vehicles
for all to authenticated using (
 (select public.is_admin()) or exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
) with check (
 (select public.is_admin()) or exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
);

create policy move_requests_customer_verified_provider_admin_read on public.move_requests
for select to authenticated using (
 customer_id=(select auth.uid()) or
 (status in ('open','quoted') and exists (
   select 1 from public.move_providers p where p.owner_user_id=(select auth.uid()) and p.status='verified'
 )) or (select public.is_admin())
);
create policy move_requests_customer_insert on public.move_requests
for insert to authenticated with check (customer_id=(select auth.uid()) and status in ('draft','open'));
create policy move_requests_customer_update on public.move_requests
for update to authenticated using (customer_id=(select auth.uid()) and status in ('draft','open','quoted'))
with check (customer_id=(select auth.uid()) and status in ('draft','open','quoted','cancelled'));

create policy move_private_locations_customer_or_paid_provider_read on public.move_request_private_locations
for select to authenticated using (
 customer_id=(select auth.uid()) or (select public.is_admin()) or exists (
  select 1 from public.move_bookings b join public.move_providers p on p.id=b.provider_id
  where b.request_id=move_request_private_locations.request_id
    and p.owner_user_id=(select auth.uid()) and b.payment_status='paid'
 )
);
create policy move_private_locations_customer_insert on public.move_request_private_locations
for insert to authenticated with check (
 customer_id=(select auth.uid()) and exists (
  select 1 from public.move_requests r where r.id=request_id and r.customer_id=(select auth.uid())
 )
);

create policy move_quotes_customer_provider_admin_read on public.move_quotes
for select to authenticated using (
 exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())) or
 exists (select 1 from public.move_requests r where r.id=request_id and r.customer_id=(select auth.uid())) or
 (select public.is_admin())
);
create policy move_quotes_verified_provider_insert on public.move_quotes
for insert to authenticated with check (
 status='submitted' and exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()) and p.status='verified'
 ) and exists (
  select 1 from public.move_requests r where r.id=request_id and r.status in ('open','quoted')
 )
);
create policy move_quotes_provider_update_own on public.move_quotes
for update to authenticated using (
 exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
) with check (
 exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
);

create policy move_bookings_participant_read on public.move_bookings
for select to authenticated using (
 customer_id=(select auth.uid()) or
 exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())) or
 (select public.is_admin())
);
create policy move_bookings_customer_insert on public.move_bookings
for insert to authenticated with check (
 customer_id=(select auth.uid()) and exists (
  select 1 from public.move_requests r where r.id=request_id and r.customer_id=(select auth.uid())
 )
);
create policy move_bookings_customer_completion_update on public.move_bookings
for update to authenticated using (
 customer_id=(select auth.uid()) and booking_status='awaiting_customer_confirmation'
) with check (
 customer_id=(select auth.uid()) and booking_status in ('completed','disputed')
);

create policy move_messages_booking_participant_read on public.move_messages
for select to authenticated using (
 exists (select 1 from public.move_bookings b where b.id=booking_id and (
  b.customer_id=(select auth.uid()) or exists (
   select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
  )
 )) or (select public.is_admin())
);
create policy move_messages_booking_participant_insert on public.move_messages
for insert to authenticated with check (
 sender_id=(select auth.uid()) and exists (
  select 1 from public.move_bookings b where b.id=booking_id and (
   b.customer_id=(select auth.uid()) or exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   )
  )
 )
);

create policy move_tracking_booking_participant_read on public.move_tracking_events
for select to authenticated using (
 exists (select 1 from public.move_bookings b where b.id=booking_id and (
  b.customer_id=(select auth.uid()) or exists (
   select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
  )
 )) or (select public.is_admin())
);
create policy move_tracking_booking_participant_insert on public.move_tracking_events
for insert to authenticated with check (
 created_by=(select auth.uid()) and exists (
  select 1 from public.move_bookings b where b.id=booking_id and (
   b.customer_id=(select auth.uid()) or exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   )
  )
 )
);

create policy move_evidence_booking_participant_read on public.move_evidence
for select to authenticated using (
 exists (select 1 from public.move_bookings b where b.id=booking_id and (
  b.customer_id=(select auth.uid()) or exists (
   select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
  )
 )) or (select public.is_admin())
);
create policy move_evidence_booking_participant_insert on public.move_evidence
for insert to authenticated with check (
 uploaded_by=(select auth.uid()) and exists (
  select 1 from public.move_bookings b where b.id=booking_id and (
   b.customer_id=(select auth.uid()) or exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   )
  )
 )
);

create policy move_reviews_participant_read on public.move_reviews
for select to authenticated using (
 exists (select 1 from public.move_bookings b where b.id=booking_id and (
  b.customer_id=(select auth.uid()) or exists (
   select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
  )
 )) or (select public.is_admin())
);
create policy move_reviews_completed_participant_insert on public.move_reviews
for insert to authenticated with check (
 reviewer_id=(select auth.uid()) and exists (
  select 1 from public.move_bookings b where b.id=booking_id and b.booking_status='completed' and (
   (reviewee_type='provider' and b.customer_id=(select auth.uid()) and provider_id=b.provider_id)
   or
   (reviewee_type='customer' and reviewee_user_id=b.customer_id and exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   ))
  )
 )
);

create policy move_disputes_participant_read on public.move_disputes
for select to authenticated using (
 exists (select 1 from public.move_bookings b where b.id=booking_id and (
  b.customer_id=(select auth.uid()) or exists (
   select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
  )
 )) or (select public.is_admin())
);
create policy move_disputes_participant_insert on public.move_disputes
for insert to authenticated with check (
 opened_by=(select auth.uid()) and exists (
  select 1 from public.move_bookings b where b.id=booking_id and (
   b.customer_id=(select auth.uid()) or exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   )
  )
 )
);
create policy move_disputes_admin_update on public.move_disputes
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

create policy move_payments_admin_only on public.move_payment_records
for all to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy move_payout_accounts_owner_admin on public.move_payout_accounts
for all to authenticated using (
 (select public.is_admin()) or exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
) with check (
 (select public.is_admin()) or exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
);
create policy move_payout_records_provider_admin_read on public.move_payout_records
for select to authenticated using (
 (select public.is_admin()) or exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
);
create policy move_payout_records_admin_update on public.move_payout_records
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

revoke all on public.move_providers, public.move_provider_verification, public.move_provider_members,
 public.move_provider_vehicles, public.move_requests, public.move_request_private_locations,
 public.move_quotes, public.move_bookings, public.move_messages, public.move_tracking_events,
 public.move_evidence, public.move_reviews, public.move_disputes, public.move_payment_records,
 public.move_payout_accounts, public.move_payout_records from anon, authenticated;

grant select,insert on public.move_providers to authenticated;
grant update (display_name,service_counties,service_towns,services,description,team_size,insurance_status) on public.move_providers to authenticated;
grant update (status) on public.move_providers to authenticated;
grant select,insert on public.move_provider_verification to authenticated;
grant update (verification_status,admin_notes,reviewed_by,reviewed_at) on public.move_provider_verification to authenticated;
grant select,insert,update on public.move_provider_members to authenticated;
grant select,insert on public.move_provider_vehicles to authenticated;
grant update (vehicle_type,make_model,registration_number,capacity_notes,logbook_document_path,insurance_document_path) on public.move_provider_vehicles to authenticated;
grant update (status) on public.move_provider_vehicles to authenticated;
grant select,insert on public.move_requests to authenticated;
grant update (pickup_county,pickup_town,pickup_area,destination_county,destination_town,destination_area,moving_date,preferred_time,urgency,services,belongings_description,estimated_item_count,pickup_floor,destination_floor,pickup_has_lift,destination_has_lift,photo_paths,customer_notes) on public.move_requests to authenticated;
grant select,insert on public.move_request_private_locations to authenticated;
grant select,insert on public.move_quotes to authenticated;
grant update (status) on public.move_quotes to authenticated;
grant select on public.move_bookings to authenticated;
grant select,insert on public.move_messages to authenticated;
grant select,insert on public.move_tracking_events to authenticated;
grant select,insert on public.move_evidence to authenticated;
grant select,insert on public.move_reviews to authenticated;
grant select,insert,update on public.move_disputes to authenticated;
grant select on public.move_payment_records to authenticated;
grant insert,update on public.move_payment_records to authenticated;
grant select,insert on public.move_payout_accounts to authenticated;
grant update (payout_method,payee_name,masked_account,external_account_token) on public.move_payout_accounts to authenticated;
grant select on public.move_payout_records to authenticated;
grant update (payout_status,payout_reference,initiated_at,paid_at,payout_method) on public.move_payout_records to authenticated;
