
create or replace function public.guard_community_property_submission()
returns trigger language plpgsql set search_path = '' as $function$
declare v_count integer; v_photo_count integer;
begin
 if new.permission_confirmed is not true then raise exception 'Confirm that you are the owner or have owner/authorised representative permission to list this house'; end if;
 if new.source_type='estate_agent' then raise exception 'Estate-agent listing submissions are disabled until EARB registration and verification are configured'; end if;
 if new.source_type='community_scout' then
  if (select auth.uid()) is null or new.submitted_by<>(select auth.uid()) then raise exception 'Community listings must be submitted by the signed-in scout'; end if;
  if not exists(select 1 from public.profiles pr join public.contributor_applications ca on ca.user_id=pr.id where pr.id=(select auth.uid()) and pr.role='contributor' and ca.status='approved') then raise exception 'Approved contributor access is required to submit community listings'; end if;
  if coalesce(cardinality(new.photo_urls),0)<5 or cardinality(new.photo_urls)>10 then raise exception 'A community listing requires 5 to 10 genuine house photos'; end if;
  if new.available_from is null then raise exception 'Enter the date the house will be available'; end if;
  perform pg_advisory_xact_lock(hashtext((select auth.uid())::text));
  select count(*) into v_count from public.properties p where p.submitted_by=(select auth.uid()) and p.source_type='community_scout' and (p.created_at at time zone 'Africa/Nairobi')::date=(now() at time zone 'Africa/Nairobi')::date;
  if v_count>=5 then raise exception 'Daily limit reached: no more than 5 community house submissions per day'; end if;
  if exists(select 1 from unnest(new.photo_urls) as u(path) where not exists(select 1 from storage.objects o where o.bucket_id='property-media' and o.name=u.path and o.owner_id=(select auth.uid())::text)) then raise exception 'All house photos must be uploaded to your own private storage'; end if;
  if new.video_path is not null and not exists(select 1 from storage.objects o where o.bucket_id='property-video' and o.name=new.video_path and o.owner_id=(select auth.uid())::text) then raise exception 'The walkthrough video must be uploaded to your own private storage'; end if;
 end if;
 return new;
end;
$function$;
