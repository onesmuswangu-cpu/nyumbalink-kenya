-- KAA NAMI development-only regression tests.
-- Preconditions: run against the isolated development project with at least
-- one existing profiles row whose role is 'customer'. These tests use synthetic
-- values and always ROLLBACK. Do not run against production.

begin;
select set_config(
  'request.jwt.claim.sub',
  (select id::text from public.profiles where role='customer' order by created_at limit 1),
  true
);
set local role authenticated;

do $$
declare
  v_request uuid;
  v_owner uuid := auth.uid();
  v_deleted integer;
  v_visible integer;
begin
  if v_owner is null then
    raise exception 'A development customer profile is required for this test';
  end if;

  insert into public.move_requests(
    customer_id,pickup_county,pickup_town,destination_county,destination_town,
    moving_date,urgency,services,belongings_description,status
  ) values (
    v_owner,'Machakos','QA Origin','Nairobi','QA Destination',
    current_date + 2,'standard',array['transport'],'SYNTHETIC_CLEANUP_SECURITY_QA','open'
  ) returning id into v_request;

  insert into public.move_request_private_locations(
    request_id,customer_id,pickup_address,destination_address,contact_phone
  ) values (
    v_request,v_owner,'SYNTHETIC PRIVATE ORIGIN','SYNTHETIC PRIVATE DESTINATION','0700000000'
  );

  update public.move_requests set status='cancelled'
  where id=v_request and customer_id=v_owner;

  perform set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000000',true);
  delete from public.move_request_private_locations where request_id=v_request;
  get diagnostics v_deleted = row_count;
  if v_deleted <> 0 then
    raise exception 'Different user unexpectedly deleted a private location';
  end if;

  perform set_config('request.jwt.claim.sub',v_owner::text,true);
  select count(*) into v_visible
  from public.move_request_private_locations where request_id=v_request;
  if v_visible <> 1 then
    raise exception 'Owner should still see the private location after denied delete';
  end if;

  delete from public.move_request_private_locations
  where request_id=v_request and customer_id=v_owner;
  get diagnostics v_deleted = row_count;
  if v_deleted <> 1 then
    raise exception 'Owner cleanup did not delete exactly one private location';
  end if;
end $$;
rollback;

begin;
select set_config(
  'request.jwt.claim.sub',
  (select id::text from public.profiles where role='customer' order by created_at limit 1),
  true
);
set local role authenticated;

do $$
declare
  v_provider uuid;
  v_owner uuid := auth.uid();
  v_deleted integer;
begin
  if v_owner is null then
    raise exception 'A development customer profile is required for this test';
  end if;

  insert into public.move_providers(
    owner_user_id,provider_type,display_name,service_counties,services,
    insurance_status,status
  ) values (
    v_owner,'individual','SYNTHETIC_QA_PROVIDER',array['Machakos'],
    array['transport'],'uninsured','pending'
  ) returning id into v_provider;

  perform set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000000',true);
  delete from public.move_providers where id=v_provider;
  get diagnostics v_deleted = row_count;
  if v_deleted <> 0 then
    raise exception 'Different user unexpectedly deleted a provider profile';
  end if;

  perform set_config('request.jwt.claim.sub',v_owner::text,true);
  delete from public.move_providers where id=v_provider and owner_user_id=v_owner;
  get diagnostics v_deleted = row_count;
  if v_deleted <> 1 then
    raise exception 'Owner could not clean up their own pending provider profile';
  end if;
end $$;
rollback;
