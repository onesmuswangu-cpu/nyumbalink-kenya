
create or replace function public.claim_house_request(p_house_request_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user uuid := auth.uid();
  v_claim_id uuid;
  v_request_status text;
  v_active_count integer;
begin
  if v_user is null then raise exception 'Sign in required.'; end if;

  if not exists (
    select 1 from public.profiles p
    join public.contributor_applications a on a.user_id=p.id
    where p.id=v_user and p.role='contributor' and a.status='approved'
  ) then
    raise exception 'An approved contributor account is required.';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(v_user::text, 0));

  select r.status into v_request_status
  from public.house_requests r
  where r.id=p_house_request_id
  for update;

  if not found or v_request_status <> 'open' then
    raise exception 'This house request is no longer available.';
  end if;

  select count(*) into v_active_count
  from public.contributor_request_claims c
  where c.contributor_id=v_user and c.status in ('claimed','submitted');

  if v_active_count >= 3 then
    raise exception 'You can have a maximum of 3 active house requests at a time.';
  end if;

  insert into public.contributor_request_claims(house_request_id,contributor_id,status)
  values(p_house_request_id,v_user,'claimed')
  returning id into v_claim_id;

  return v_claim_id;
exception
  when unique_violation then
    raise exception 'This request has already been claimed by another contributor or is already active for you.';
end;
$function$;

create or replace function public.release_house_request_claim(p_claim_id uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user uuid := auth.uid();
  v_rows integer;
begin
  if v_user is null then raise exception 'Sign in required.'; end if;

  update public.contributor_request_claims c
  set status='released', updated_at=pg_catalog.now()
  where c.id=p_claim_id
    and c.contributor_id=v_user
    and c.status='claimed'
    and not exists (
      select 1 from public.house_leads l where l.claim_id=c.id
    );

  get diagnostics v_rows = row_count;
  if v_rows=0 then
    raise exception 'Claim not found, not yours, already submitted, or no longer releasable.';
  end if;
  return true;
end;
$function$;

create or replace function public.get_my_contributor_claims()
returns table (
  claim_id uuid,
  claim_status text,
  lead_status text,
  preferred_location text,
  budget numeric,
  property_type text
)
language plpgsql
security definer
set search_path = ''
as $function$
declare v_user uuid := auth.uid();
begin
  if v_user is null then raise exception 'Sign in required.'; end if;
  if not exists (
    select 1 from public.profiles p
    join public.contributor_applications a on a.user_id=p.id
    where p.id=v_user and p.role='contributor' and a.status='approved'
  ) then
    raise exception 'An approved contributor account is required.';
  end if;

  return query
  select c.id, c.status, l.status, r.preferred_location, r.budget, r.property_type
  from public.contributor_request_claims c
  join public.house_requests r on r.id=c.house_request_id
  left join public.house_leads l on l.claim_id=c.id
  where c.contributor_id=v_user
  order by c.claimed_at desc;
end;
$function$;

create or replace function public.submit_house_lead(
  p_claim_id uuid,
  p_property_title text,
  p_county text,
  p_town text,
  p_neighbourhood text,
  p_property_type text,
  p_monthly_rent numeric,
  p_landlord_name text,
  p_landlord_phone text,
  p_permission_confirmed boolean,
  p_notes text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user uuid := auth.uid();
  v_lead_id uuid;
begin
  if v_user is null then raise exception 'Sign in required.'; end if;
  if not exists (
    select 1 from public.profiles p
    join public.contributor_applications a on a.user_id=p.id
    where p.id=v_user and p.role='contributor' and a.status='approved'
  ) then
    raise exception 'An approved contributor account is required.';
  end if;
  if p_permission_confirmed is distinct from true then
    raise exception 'You must confirm that you have permission to share these property and contact details.';
  end if;
  if pg_catalog.length(pg_catalog.btrim(coalesce(p_property_title,''))) not between 3 and 160
     or pg_catalog.length(pg_catalog.btrim(coalesce(p_county,''))) not between 2 and 80
     or pg_catalog.length(pg_catalog.btrim(coalesce(p_town,''))) not between 2 and 100
     or pg_catalog.length(pg_catalog.btrim(coalesce(p_property_type,''))) not between 2 and 80
     or p_monthly_rent is null or p_monthly_rent <= 0
     or pg_catalog.length(pg_catalog.btrim(coalesce(p_landlord_name,''))) not between 2 and 160
     or pg_catalog.length(pg_catalog.btrim(coalesce(p_landlord_phone,''))) not between 7 and 40 then
    raise exception 'Please provide valid property, rent and landlord contact details.';
  end if;

  perform 1 from public.contributor_request_claims c
  where c.id=p_claim_id
    and c.contributor_id=v_user
    and c.status='claimed'
  for update;

  if not found then
    raise exception 'This claim is not yours, is not active, or has already been submitted.';
  end if;

  insert into public.house_leads(
    claim_id,submitted_by,property_title,county,town,neighbourhood,
    property_type,monthly_rent,landlord_name,landlord_phone,
    permission_confirmed,notes,status
  ) values (
    p_claim_id,v_user,pg_catalog.btrim(p_property_title),
    pg_catalog.btrim(p_county),pg_catalog.btrim(p_town),
    nullif(pg_catalog.btrim(coalesce(p_neighbourhood,'')),''),
    pg_catalog.btrim(p_property_type),p_monthly_rent,
    pg_catalog.btrim(p_landlord_name),pg_catalog.btrim(p_landlord_phone),
    true,nullif(pg_catalog.btrim(coalesce(p_notes,'')),''),'submitted'
  )
  returning id into v_lead_id;

  update public.contributor_request_claims
  set status='submitted', submitted_at=pg_catalog.now(), updated_at=pg_catalog.now()
  where id=p_claim_id and contributor_id=v_user and status='claimed';

  return v_lead_id;
end;
$function$;

create or replace function public.admin_review_contributor_application(
  p_application_id uuid,
  p_status text,
  p_admin_notes text default null
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_admin uuid := auth.uid();
  v_user uuid;
  v_old_role text;
  v_rows integer;
begin
  if v_admin is null or not public.is_admin() then
    raise exception 'Administrator access required.';
  end if;
  if p_status not in ('approved','rejected') then
    raise exception 'Invalid application status.';
  end if;

  select a.user_id into v_user
  from public.contributor_applications a
  where a.id=p_application_id and a.status='pending'
  for update;

  if not found then raise exception 'Application not found or already reviewed.'; end if;

  if p_status='approved' then
    select p.role into v_old_role
    from public.profiles p where p.id=v_user for update;

    if not found or v_old_role <> 'customer' then
      raise exception 'Only a customer account can be approved as a contributor.';
    end if;

    perform pg_catalog.set_config('app.role_change_target',v_user::text,true);
    perform pg_catalog.set_config('app.role_change_actor',v_admin::text,true);

    update public.profiles set role='contributor' where id=v_user;

    insert into public.role_change_audit(target_user_id,actor_admin_id,old_role,new_role,reason)
    values(v_user,v_admin,v_old_role,'contributor',
      'Approved contributor application '||p_application_id::text);

    perform pg_catalog.set_config('app.role_change_target','',true);
    perform pg_catalog.set_config('app.role_change_actor','',true);
  end if;

  update public.contributor_applications
  set status=p_status,
      admin_notes=nullif(pg_catalog.btrim(coalesce(p_admin_notes,'')),''),
      reviewed_at=pg_catalog.now(),
      reviewed_by=v_admin
  where id=p_application_id and status='pending';

  get diagnostics v_rows=row_count;
  if v_rows=0 then raise exception 'Application review did not update a row.'; end if;
  return true;
end;
$function$;

-- Required by the current contributor dashboard: expose only non-private fields
-- from open requests to approved contributors.
create or replace function public.get_available_house_requests()
returns table (
  id uuid,
  preferred_location text,
  budget numeric,
  property_type text
)
language plpgsql
security definer
set search_path = ''
as $function$
declare v_user uuid := auth.uid();
begin
  if v_user is null then raise exception 'Sign in required.'; end if;
  if not exists (
    select 1 from public.profiles p
    join public.contributor_applications a on a.user_id=p.id
    where p.id=v_user and p.role='contributor' and a.status='approved'
  ) then
    raise exception 'An approved contributor account is required.';
  end if;

  return query
  select r.id,r.preferred_location,r.budget,r.property_type
  from public.house_requests r
  where r.status='open'
    and not exists (
      select 1 from public.contributor_request_claims c
      where c.house_request_id=r.id and c.status in ('claimed','submitted')
    )
  order by r.created_at desc
  limit 100;
end;
$function$;

revoke all on function public.claim_house_request(uuid) from public, anon;
revoke all on function public.release_house_request_claim(uuid) from public, anon;
revoke all on function public.get_my_contributor_claims() from public, anon;
revoke all on function public.submit_house_lead(uuid,text,text,text,text,text,numeric,text,text,boolean,text) from public, anon;
revoke all on function public.admin_review_contributor_application(uuid,text,text) from public, anon;
revoke all on function public.get_available_house_requests() from public, anon;

grant execute on function public.claim_house_request(uuid) to authenticated;
grant execute on function public.release_house_request_claim(uuid) to authenticated;
grant execute on function public.get_my_contributor_claims() to authenticated;
grant execute on function public.submit_house_lead(uuid,text,text,text,text,text,numeric,text,text,boolean,text) to authenticated;
grant execute on function public.admin_review_contributor_application(uuid,text,text) to authenticated;
grant execute on function public.get_available_house_requests() to authenticated;
