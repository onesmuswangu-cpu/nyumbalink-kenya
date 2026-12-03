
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
