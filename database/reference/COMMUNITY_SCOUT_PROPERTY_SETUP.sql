-- KAA NAMI community house-scout listing setup.
-- Apply after the baseline public.properties, profiles, contributor_applications and public.is_admin() exist.
-- This script is a development reference; legal/EARB approval is still required before public use.

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('property-media','property-media',false,5242880,array['image/jpeg','image/png','image/webp'])
on conflict(id) do update set public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;

alter table public.properties
 add column if not exists source_type text not null default 'owner',
 add column if not exists permission_confirmed boolean not null default false,
 add column if not exists available_from date,
 add column if not exists expires_at timestamptz,
 add column if not exists reconfirmed_at timestamptz,
 add column if not exists amenities text[] not null default '{}',
 add column if not exists video_path text;

alter table public.properties drop constraint if exists properties_source_type_check;
alter table public.properties add constraint properties_source_type_check check (source_type in ('owner','community_scout','estate_agent'));

create table if not exists public.property_private_contacts (
 property_id uuid primary key references public.properties(id) on delete cascade,
 submitted_by uuid not null references public.profiles(id) on delete restrict,
 contact_name text not null check (char_length(btrim(contact_name)) between 2 and 120),
 contact_phone text not null check (char_length(btrim(contact_phone)) between 7 and 30),
 permission_method text not null check (permission_method in ('in_person','phone','whatsapp','other')),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.property_private_contacts enable row level security;
revoke all on public.property_private_contacts from anon,authenticated;
grant select,insert on public.property_private_contacts to authenticated;
grant update(contact_name,contact_phone,permission_method,updated_at) on public.property_private_contacts to authenticated;

drop policy if exists property_private_contacts_owner_admin_read on public.property_private_contacts;
drop policy if exists property_private_contacts_owner_insert on public.property_private_contacts;
drop policy if exists property_private_contacts_owner_update on public.property_private_contacts;
create policy property_private_contacts_owner_admin_read on public.property_private_contacts
for select to authenticated using (submitted_by=(select auth.uid()) or (select public.is_admin()));
create policy property_private_contacts_owner_insert on public.property_private_contacts
for insert to authenticated with check (
 submitted_by=(select auth.uid()) and exists (
  select 1 from public.properties p where p.id=property_id and p.submitted_by=(select auth.uid()) and p.source_type='community_scout'
 )
);
create policy property_private_contacts_owner_update on public.property_private_contacts
for update to authenticated using (
 (submitted_by=(select auth.uid()) and exists(select 1 from public.properties p where p.id=property_id and p.status='pending'))
 or (select public.is_admin())
) with check (
 (submitted_by=(select auth.uid()) and exists(select 1 from public.properties p where p.id=property_id and p.status='pending'))
 or (select public.is_admin())
);

drop policy if exists properties_public_read_approved on public.properties;
drop policy if exists properties_authenticated_read on public.properties;
create policy properties_public_read_approved on public.properties for select to anon using (status='approved' and (expires_at is null or expires_at>now()));
create policy properties_authenticated_read on public.properties
for select to authenticated using (
 (status='approved' and (expires_at is null or expires_at>now()))
 or submitted_by=(select auth.uid())
 or (select public.is_admin())
);

revoke select on public.properties from anon,public;
grant select (id,title,description,property_type,county,town,neighbourhood,monthly_rent,bedrooms,bathrooms,status,created_at,photo_urls,source_type,available_from,expires_at,amenities,video_path) on public.properties to anon;
create or replace view public.available_properties with (security_barrier=true,security_invoker=true) as
select id,title,description,property_type,county,town,neighbourhood,monthly_rent,bedrooms,bathrooms,status,created_at,photo_urls,source_type,available_from,expires_at,amenities,video_path
from public.properties where status='approved' and (expires_at is null or expires_at>now());
grant select on public.available_properties to anon,authenticated;

drop policy if exists properties_reconfirm_own on public.properties;
drop policy if exists properties_admin_or_owner_update on public.properties;
create policy properties_admin_or_owner_update on public.properties
for update to authenticated using (
 (select public.is_admin())
 or (submitted_by=(select auth.uid()) and source_type='community_scout' and status='approved')
) with check (
 (select public.is_admin())
 or (submitted_by=(select auth.uid()) and source_type='community_scout' and status='approved')
);
grant update(status,permission_confirmed,expires_at,reconfirmed_at) on public.properties to authenticated;

create or replace function public.guard_community_property_submission()
returns trigger language plpgsql set search_path = '' as $function$
declare v_count integer; v_photo_count integer;
begin
 if new.permission_confirmed is not true then
  raise exception 'Confirm that you are the owner or have owner/authorised representative permission to list this house';
 end if;
 if new.source_type='estate_agent' then raise exception 'Estate-agent listing submissions are disabled until EARB registration and verification are configured'; end if;
 if new.source_type='community_scout' then
  if (select auth.uid()) is null or new.submitted_by<>(select auth.uid()) then raise exception 'Community listings must be submitted by the signed-in scout'; end if;
  if not exists(select 1 from public.profiles pr join public.contributor_applications ca on ca.user_id=pr.id where pr.id=(select auth.uid()) and pr.role='contributor' and ca.status='approved') then
   raise exception 'Approved contributor access is required to submit community listings';
  end if;
  if coalesce(cardinality(new.photo_urls),0)<5 or cardinality(new.photo_urls)>10 then raise exception 'A community listing requires 5 to 10 genuine house photos'; end if;
  if new.available_from is null then raise exception 'Enter the date the house will be available'; end if;
  perform pg_advisory_xact_lock(hashtext((select auth.uid())::text));
  select count(*) into v_count from public.properties p
   where p.submitted_by=(select auth.uid()) and p.source_type='community_scout'
     and (p.created_at at time zone 'Africa/Nairobi')::date=(now() at time zone 'Africa/Nairobi')::date;
  if v_count>=5 then raise exception 'Daily limit reached: no more than 5 community house submissions per day'; end if;
  if exists(select 1 from unnest(new.photo_urls) as u(path) where not exists(select 1 from storage.objects o where o.bucket_id='property-media' and o.name=u.path and o.owner_id=(select auth.uid())::text)) then
   raise exception 'All house photos must be uploaded to your own private folder';
  end if;
  select count(*) into v_photo_count from storage.objects o where o.bucket_id='property-media' and o.name=any(new.photo_urls) and o.owner_id=(select auth.uid())::text;
  if v_photo_count<>cardinality(new.photo_urls) then raise exception 'One or more house photos are missing from private storage'; end if;
  if new.video_path is not null then
   if not exists(select 1 from storage.objects o where o.bucket_id='property-video' and o.name=new.video_path and o.owner_id=(select auth.uid())::text) then raise exception 'The walkthrough video must exist in your own private storage'; end if;
  end if;
 end if;
 return new;
end;
$function$;
revoke all on function public.guard_community_property_submission() from public,anon,authenticated;
drop trigger if exists guard_community_property_submission on public.properties;
create trigger guard_community_property_submission before insert on public.properties
for each row execute function public.guard_community_property_submission();

create or replace function public.guard_community_property_reconfirmation()
returns trigger language plpgsql set search_path = '' as $function$
begin
 if old.source_type='community_scout' and (
  new.expires_at is distinct from old.expires_at or
  new.reconfirmed_at is distinct from old.reconfirmed_at or
  new.permission_confirmed is distinct from old.permission_confirmed
 ) then
  if not coalesce(public.is_admin(),false) and (select auth.uid()) is distinct from old.submitted_by then
   raise exception 'Only the listing scout or KAA NAMI admin can reconfirm this listing';
  end if;
  if new.status<>old.status or new.source_type<>old.source_type or new.submitted_by<>old.submitted_by then
   raise exception 'Reconfirmation cannot change listing ownership or review status';
  end if;
  if new.permission_confirmed is not true or new.expires_at is null or new.expires_at<=now() or new.expires_at>now()+interval '7 days 1 minute' then
   raise exception 'Reconfirmation must confirm availability and extend expiry by no more than 7 days';
  end if;
 end if;
 return new;
end;
$function$;
revoke all on function public.guard_community_property_reconfirmation() from public,anon,authenticated;
drop trigger if exists guard_community_property_reconfirmation on public.properties;
create trigger guard_community_property_reconfirmation before update on public.properties
for each row execute function public.guard_community_property_reconfirmation();

create or replace function public.submit_community_property(
 p_title text,p_description text,p_property_type text,p_county text,p_town text,p_neighbourhood text,
 p_monthly_rent numeric,p_bedrooms integer,p_bathrooms integer,p_amenities text[],p_available_from date,
 p_photo_paths text[],p_video_path text,p_contact_name text,p_contact_phone text,p_permission_method text
)
returns uuid language plpgsql security invoker set search_path = '' as $function$
declare v_id uuid; v_photo_count integer;
begin
 if (select auth.uid()) is null then raise exception 'Sign in required'; end if;
 if not exists(select 1 from public.profiles pr join public.contributor_applications ca on ca.user_id=pr.id where pr.id=(select auth.uid()) and pr.role='contributor' and ca.status='approved') then
  raise exception 'Your contributor application must be approved first';
 end if;
 if p_title is null or char_length(btrim(p_title))<3 then raise exception 'Enter a clear property title'; end if;
 if p_contact_name is null or char_length(btrim(p_contact_name))<2 or p_contact_phone is null or char_length(btrim(p_contact_phone))<7 then
  raise exception 'Provide the owner or authorised representative contact details';
 end if;
 if p_permission_method not in ('in_person','phone','whatsapp','other') then raise exception 'Select how permission was confirmed'; end if;
 if coalesce(cardinality(p_photo_paths),0)<5 or cardinality(p_photo_paths)>10 then raise exception 'Upload 5 to 10 genuine photos of this house'; end if;
 select count(*) into v_photo_count from storage.objects o where o.bucket_id='property-media' and o.name=any(p_photo_paths) and o.owner_id=(select auth.uid())::text;
 if v_photo_count<>cardinality(p_photo_paths) then raise exception 'One or more house photos are missing from private storage'; end if;
 if p_video_path is not null then
  if not exists(select 1 from storage.objects o where o.bucket_id='property-video' and o.name=p_video_path and o.owner_id=(select auth.uid())::text) then raise exception 'Walkthrough video is missing or does not belong to your account'; end if;
 end if;
 insert into public.properties(submitted_by,title,description,property_type,county,town,neighbourhood,monthly_rent,bedrooms,bathrooms,status,photo_urls,source_type,permission_confirmed,available_from,amenities,video_path)
 values((select auth.uid()),btrim(p_title),p_description,p_property_type,btrim(p_county),btrim(p_town),nullif(btrim(p_neighbourhood),''),p_monthly_rent,greatest(coalesce(p_bedrooms,0),0),greatest(coalesce(p_bathrooms,0),0),'pending',p_photo_paths,'community_scout',true,p_available_from,coalesce(p_amenities,'{}'),p_video_path)
 returning id into v_id;
 insert into public.property_private_contacts(property_id,submitted_by,contact_name,contact_phone,permission_method)
 values(v_id,(select auth.uid()),btrim(p_contact_name),btrim(p_contact_phone),p_permission_method);
 return v_id;
end;
$function$;
revoke all on function public.submit_community_property(text,text,text,text,text,text,numeric,integer,integer,text[],date,text[],text,text,text,text) from public,anon;
grant execute on function public.submit_community_property(text,text,text,text,text,text,numeric,integer,integer,text[],date,text[],text,text,text,text) to authenticated;

create or replace function public.reconfirm_community_property(p_property_id uuid,p_still_available boolean,p_permission_confirmed boolean)
returns boolean language plpgsql security invoker set search_path = '' as $function$
begin
 if not coalesce(p_still_available,false) or not coalesce(p_permission_confirmed,false) then
  raise exception 'Confirm that the house is still available and owner/representative permission remains valid';
 end if;
 if not exists(select 1 from public.profiles pr join public.contributor_applications ca on ca.user_id=pr.id where pr.id=(select auth.uid()) and pr.role='contributor' and ca.status='approved') then
  raise exception 'Approved contributor access is required to renew a community listing';
 end if;
 update public.properties p
 set permission_confirmed=true,expires_at=now()+interval '7 days',reconfirmed_at=now()
 where p.id=p_property_id and p.submitted_by=(select auth.uid()) and p.source_type='community_scout' and p.status='approved'
 and exists(select 1 from public.property_private_contacts pc where pc.property_id=p.id and pc.submitted_by=p.submitted_by);
 return found;
end;
$function$;
revoke all on function public.reconfirm_community_property(uuid,boolean,boolean) from public,anon;
grant execute on function public.reconfirm_community_property(uuid,boolean,boolean) to authenticated;

create or replace function public.admin_set_property_status(p_property_id uuid,p_status text)
returns boolean language plpgsql security invoker set search_path = '' as $function$
declare p public.properties%rowtype;
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Admin access required'; end if;
 if p_status not in ('approved','rejected') then raise exception 'Invalid status'; end if;
 select * into p from public.properties where id=p_property_id and status='pending' for update;
 if not found then return false; end if;
 if p_status='approved' and p.source_type='community_scout' then
  if p.permission_confirmed is not true or coalesce(cardinality(p.photo_urls),0)<5 or cardinality(p.photo_urls)>10 or p.available_from is null then
   raise exception 'Community listing is missing required permission, availability or photo evidence';
  end if;
  if not exists(select 1 from public.property_private_contacts pc where pc.property_id=p.id and pc.submitted_by=p.submitted_by) then
   raise exception 'Private owner/authorised representative contact is required before approval';
  end if;
  update public.properties set status='approved',expires_at=now()+interval '7 days',reconfirmed_at=now() where id=p.id;
 else
  update public.properties set status=p_status,expires_at=null,reconfirmed_at=null where id=p.id;
 end if;
 return found;
end;
$function$;
revoke all on function public.admin_set_property_status(uuid,text) from public,anon;
grant execute on function public.admin_set_property_status(uuid,text) to authenticated;

create index if not exists properties_scout_expiry_idx on public.properties(source_type,expires_at,status);
create index if not exists properties_duplicate_review_idx on public.properties(county,town,neighbourhood,property_type,monthly_rent) where status in ('pending','approved');
create index if not exists property_private_contacts_submitted_by_idx on public.property_private_contacts(submitted_by);

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('property-video','property-video',false,52428800,array['video/mp4','video/quicktime','video/webm'])
on conflict(id) do update set public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;

drop policy if exists property_video_select_approved on storage.objects;
drop policy if exists property_video_select_authenticated on storage.objects;
drop policy if exists property_video_insert_own on storage.objects;
drop policy if exists property_video_delete_own_admin on storage.objects;
create policy property_video_select_approved on storage.objects
for select to anon using (
 bucket_id='property-video' and exists (
  select 1 from public.available_properties p where p.video_path=storage.objects.name
 )
);
create policy property_video_select_authenticated on storage.objects
for select to authenticated using (
 bucket_id='property-video' and (
  owner_id=(select auth.uid())::text
  or (select public.is_admin())
  or exists(select 1 from public.available_properties p where p.video_path=storage.objects.name)
 )
);
create policy property_video_insert_own on storage.objects
for insert to authenticated with check (bucket_id='property-video' and owner_id=(select auth.uid())::text);
create policy property_video_delete_own_admin on storage.objects
for delete to authenticated using (bucket_id='property-video' and (owner_id=(select auth.uid())::text or (select public.is_admin())));

drop policy if exists property_media_select_approved on storage.objects;
drop policy if exists property_media_select_authenticated on storage.objects;
create policy property_media_select_approved on storage.objects
for select to anon using (
 bucket_id='property-media' and exists (
  select 1 from public.available_properties p where p.photo_urls @> array[storage.objects.name]
 )
);
create policy property_media_select_authenticated on storage.objects
for select to authenticated using (
 bucket_id='property-media' and (
  owner_id=(select auth.uid())::text
  or (select public.is_admin())
  or exists(select 1 from public.available_properties p where p.photo_urls @> array[storage.objects.name])
 )
);
