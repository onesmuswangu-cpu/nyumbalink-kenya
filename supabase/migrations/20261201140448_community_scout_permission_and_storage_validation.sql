
create or replace function public.guard_community_property_submission()
returns trigger language plpgsql set search_path = '' as $function$
declare v_count integer; v_photo_count integer;
begin
 if new.permission_confirmed is not true then raise exception 'Confirm that you are the owner or have the owner/authorised representative permission to list this house'; end if;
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
  if exists(select 1 from unnest(new.photo_urls) as u(path) where split_part(u.path,'/',1)<>(select auth.uid())::text) then
   raise exception 'All house photos must be uploaded to your own private folder';
  end if;
  select count(*) into v_photo_count from storage.objects o where o.bucket_id='property-media' and o.name=any(new.photo_urls);
  if v_photo_count<>cardinality(new.photo_urls) then raise exception 'One or more house photos are missing from private storage'; end if;
  if new.video_path is not null then
   if split_part(new.video_path,'/',1)<>(select auth.uid())::text then raise exception 'The walkthrough video must be uploaded to your own private folder'; end if;
   if not exists(select 1 from storage.objects o where o.bucket_id='property-video' and o.name=new.video_path) then raise exception 'The walkthrough video is missing from private storage'; end if;
  end if;
 end if;
 return new;
end;
$function$;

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
 if exists(select 1 from unnest(p_photo_paths) as u(path) where split_part(u.path,'/',1)<>(select auth.uid())::text) then raise exception 'Photo paths must belong to your account'; end if;
 select count(*) into v_photo_count from storage.objects o where o.bucket_id='property-media' and o.name=any(p_photo_paths);
 if v_photo_count<>cardinality(p_photo_paths) then raise exception 'One or more house photos are missing from private storage'; end if;
 if p_video_path is not null then
  if split_part(p_video_path,'/',1)<>(select auth.uid())::text then raise exception 'Video path must belong to your account'; end if;
  if not exists(select 1 from storage.objects o where o.bucket_id='property-video' and o.name=p_video_path) then raise exception 'Walkthrough video is missing from private storage'; end if;
 end if;
 insert into public.properties(submitted_by,title,description,property_type,county,town,neighbourhood,monthly_rent,bedrooms,bathrooms,status,photo_urls,source_type,permission_confirmed,available_from,amenities,video_path)
 values((select auth.uid()),btrim(p_title),p_description,p_property_type,btrim(p_county),btrim(p_town),nullif(btrim(p_neighbourhood),''),p_monthly_rent,greatest(coalesce(p_bedrooms,0),0),greatest(coalesce(p_bathrooms,0),0),'pending',p_photo_paths,'community_scout',true,p_available_from,coalesce(p_amenities,'{}'),p_video_path)
 returning id into v_id;
 insert into public.property_private_contacts(property_id,submitted_by,contact_name,contact_phone,permission_method)
 values(v_id,(select auth.uid()),btrim(p_contact_name),btrim(p_contact_phone),p_permission_method);
 return v_id;
end;
$function$;
