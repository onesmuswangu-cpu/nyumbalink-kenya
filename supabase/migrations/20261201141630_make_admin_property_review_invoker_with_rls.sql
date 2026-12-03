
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
