
drop policy if exists properties_public_read_approved on public.properties;
create policy properties_public_read_approved on public.properties
for select to anon using (status='approved' and (expires_at is null or expires_at>now()));

revoke select on public.properties from anon,public;
grant select (
 id,title,description,property_type,county,town,neighbourhood,monthly_rent,bedrooms,bathrooms,status,created_at,
 photo_urls,source_type,available_from,expires_at,amenities,video_path
) on public.properties to anon;

create or replace view public.available_properties
with (security_barrier=true,security_invoker=true)
as
select id,title,description,property_type,county,town,neighbourhood,monthly_rent,bedrooms,bathrooms,status,created_at,photo_urls,source_type,available_from,expires_at,amenities,video_path
from public.properties
where status='approved' and (expires_at is null or expires_at>now());

grant select on public.available_properties to anon,authenticated;
