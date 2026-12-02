
create or replace function public.guard_move_provider_profile_changes()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
 if new.status is distinct from old.status and not coalesce(public.is_admin(),false) then
  raise exception 'Only KAA NAMI administrators can change provider verification status';
 end if;
 if new.insurance_status is distinct from old.insurance_status
    and new.insurance_status = 'insured'
    and not coalesce(public.is_admin(),false) then
  raise exception 'Insurance status can only be verified by KAA NAMI';
 end if;
 return new;
end;
$$;
revoke all on function public.guard_move_provider_profile_changes() from public,anon,authenticated;
create trigger guard_move_provider_profile_changes
before update on public.move_providers
for each row execute function public.guard_move_provider_profile_changes();

create or replace function public.guard_move_vehicle_status()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
 if new.status is distinct from old.status and not coalesce(public.is_admin(),false) then
  raise exception 'Only KAA NAMI administrators can verify vehicle documents';
 end if;
 return new;
end;
$$;
revoke all on function public.guard_move_vehicle_status() from public,anon,authenticated;
create trigger guard_move_vehicle_status
before update on public.move_provider_vehicles
for each row execute function public.guard_move_vehicle_status();

create or replace function public.guard_move_quote_status()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
 if new.status is distinct from old.status then
  if not (
   old.status='submitted' and new.status='withdrawn'
   and exists (select 1 from public.move_providers p where p.id=old.provider_id and p.owner_user_id=(select auth.uid()))
  ) and not coalesce(public.is_admin(),false) then
   raise exception 'Quote status transition is not permitted';
  end if;
 end if;
 return new;
end;
$$;
revoke all on function public.guard_move_quote_status() from public,anon,authenticated;
create trigger guard_move_quote_status
before update on public.move_quotes
for each row execute function public.guard_move_quote_status();

create or replace function public.guard_move_tracking_event()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
 v_customer uuid;
 v_provider_owner uuid;
begin
 select b.customer_id,p.owner_user_id into v_customer,v_provider_owner
 from public.move_bookings b join public.move_providers p on p.id=b.provider_id
 where b.id=new.booking_id;
 if not found then raise exception 'Booking not found'; end if;
 if coalesce(public.is_admin(),false) then return new; end if;
 if new.created_by=(select auth.uid()) and new.event_type='problem_reported' and v_customer=(select auth.uid()) then
  return new;
 end if;
 if new.created_by=(select auth.uid()) and new.event_type in ('provider_on_the_way','moving_in_progress','move_completed') and v_provider_owner=(select auth.uid()) then
  return new;
 end if;
 raise exception 'You are not allowed to create this tracking event';
end;
$$;
revoke all on function public.guard_move_tracking_event() from public,anon,authenticated;
create trigger guard_move_tracking_event
before insert on public.move_tracking_events
for each row execute function public.guard_move_tracking_event();

create index if not exists move_bookings_customer_id_idx on public.move_bookings(customer_id);
create index if not exists move_bookings_provider_id_idx on public.move_bookings(provider_id);
create index if not exists move_disputes_opened_by_idx on public.move_disputes(opened_by);
create index if not exists move_disputes_resolved_by_idx on public.move_disputes(resolved_by);
create index if not exists move_evidence_uploaded_by_idx on public.move_evidence(uploaded_by);
create index if not exists move_messages_sender_id_idx on public.move_messages(sender_id);
create index if not exists move_payment_records_verified_by_idx on public.move_payment_records(verified_by);
create index if not exists move_payout_accounts_provider_id_idx on public.move_payout_accounts(provider_id);
create index if not exists move_payout_records_provider_id_idx on public.move_payout_records(provider_id);
create index if not exists move_provider_members_user_id_idx on public.move_provider_members(user_id);
create index if not exists move_provider_vehicles_provider_id_idx on public.move_provider_vehicles(provider_id);
create index if not exists move_provider_verification_submitted_by_idx on public.move_provider_verification(submitted_by);
create index if not exists move_provider_verification_reviewed_by_idx on public.move_provider_verification(reviewed_by);
create index if not exists move_quotes_provider_id_idx on public.move_quotes(provider_id);
create index if not exists move_request_private_locations_customer_id_idx on public.move_request_private_locations(customer_id);
create index if not exists move_requests_customer_id_idx on public.move_requests(customer_id);
create index if not exists move_reviews_reviewer_id_idx on public.move_reviews(reviewer_id);
create index if not exists move_reviews_provider_id_idx on public.move_reviews(provider_id);
create index if not exists move_reviews_reviewee_user_id_idx on public.move_reviews(reviewee_user_id);
create index if not exists move_tracking_events_created_by_idx on public.move_tracking_events(created_by);

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values
 ('move-provider-private','move-provider-private',false,10485760,array['image/jpeg','image/png','image/webp','application/pdf']),
 ('move-job-evidence','move-job-evidence',false,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set
 public=false,
 file_size_limit=excluded.file_size_limit,
 allowed_mime_types=excluded.allowed_mime_types;

create policy move_provider_private_upload_own on storage.objects
for insert to authenticated with check (
 bucket_id='move-provider-private' and (storage.foldername(name))[1]=(select auth.uid())::text
);
create policy move_provider_private_read_owner_admin on storage.objects
for select to authenticated using (
 bucket_id='move-provider-private' and (
  (storage.foldername(name))[1]=(select auth.uid())::text or (select public.is_admin())
 )
);
create policy move_provider_private_delete_own on storage.objects
for delete to authenticated using (
 bucket_id='move-provider-private' and (storage.foldername(name))[1]=(select auth.uid())::text
);

create policy move_job_evidence_upload_participant on storage.objects
for insert to authenticated with check (
 bucket_id='move-job-evidence'
 and (storage.foldername(name))[2]=(select auth.uid())::text
 and exists (
  select 1 from public.move_bookings b
  join public.move_providers p on p.id=b.provider_id
  where b.id=(storage.foldername(name))[1]::uuid
    and (b.customer_id=(select auth.uid()) or p.owner_user_id=(select auth.uid()))
 )
);
create policy move_job_evidence_read_participant on storage.objects
for select to authenticated using (
 bucket_id='move-job-evidence' and (
  (select public.is_admin()) or exists (
   select 1 from public.move_bookings b
   join public.move_providers p on p.id=b.provider_id
   where b.id=(storage.foldername(name))[1]::uuid
     and (b.customer_id=(select auth.uid()) or p.owner_user_id=(select auth.uid()))
  )
 )
);
