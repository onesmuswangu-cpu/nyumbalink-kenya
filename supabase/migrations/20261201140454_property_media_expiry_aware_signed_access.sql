
drop policy if exists property_media_select_approved on storage.objects;
drop policy if exists property_media_select_authenticated on storage.objects;
create policy property_media_select_approved on storage.objects
for select to anon using (
 bucket_id='property-media' and exists (
  select 1 from public.properties p
  where p.status='approved' and (p.expires_at is null or p.expires_at>now()) and p.photo_urls @> array[storage.objects.name]
 )
);
create policy property_media_select_authenticated on storage.objects
for select to authenticated using (
 bucket_id='property-media' and (
  (storage.foldername(name))[1]=(select auth.uid())::text
  or (select public.is_admin())
  or exists (
   select 1 from public.properties p
   where p.status='approved' and (p.expires_at is null or p.expires_at>now()) and p.photo_urls @> array[storage.objects.name]
  )
 )
);
