
create or replace view public.available_properties
with (security_barrier=true)
as
select id,title,description,property_type,county,town,neighbourhood,monthly_rent,bedrooms,bathrooms,status,created_at,photo_urls,source_type,available_from,expires_at,amenities,video_path
from public.properties
where status='approved' and (expires_at is null or expires_at>now());

revoke select on public.properties from anon,public;
grant select on public.available_properties to anon,authenticated;
drop policy if exists properties_public_read_approved on public.properties;

drop policy if exists property_media_select_approved on storage.objects;
create policy property_media_select_approved on storage.objects
for select to anon using (
 bucket_id='property-media' and exists (
  select 1 from public.available_properties p where p.photo_urls @> array[storage.objects.name]
 )
);
drop policy if exists property_video_select_approved on storage.objects;
create policy property_video_select_approved on storage.objects
for select to anon using (
 bucket_id='property-video' and exists (
  select 1 from public.available_properties p where p.video_path=storage.objects.name
 )
);
