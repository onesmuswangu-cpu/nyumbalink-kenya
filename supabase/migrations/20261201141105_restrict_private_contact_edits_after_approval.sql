
drop policy if exists property_private_contacts_owner_update on public.property_private_contacts;
create policy property_private_contacts_owner_update on public.property_private_contacts
for update to authenticated using (
 (submitted_by=(select auth.uid()) and exists(select 1 from public.properties p where p.id=property_id and p.status='pending'))
 or (select public.is_admin())
) with check (
 (submitted_by=(select auth.uid()) and exists(select 1 from public.properties p where p.id=property_id and p.status='pending'))
 or (select public.is_admin())
);
