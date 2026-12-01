-- KAA NAMI property-media storage setup for the development environment.
-- Requires public.properties, public.is_admin(), Supabase Storage and its standard storage.objects table.
-- Private bucket: approved listing photos are delivered using short-lived signed URLs only.

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('property-media','property-media',false,5242880,array['image/jpeg','image/png','image/webp'])
on conflict(id) do update set public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;

drop policy if exists property_media_select_approved on storage.objects;
drop policy if exists property_media_select_owner_admin on storage.objects;
drop policy if exists property_media_select_authenticated on storage.objects;
drop policy if exists property_media_insert_own on storage.objects;
drop policy if exists property_media_delete_own_admin on storage.objects;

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

create policy property_media_insert_own on storage.objects
for insert to authenticated with check (
 bucket_id='property-media' and (storage.foldername(name))[1]=(select auth.uid())::text
);

create policy property_media_delete_own_admin on storage.objects
for delete to authenticated using (
 bucket_id='property-media' and (
  (storage.foldername(name))[1]=(select auth.uid())::text
  or (select public.is_admin())
 )
);
