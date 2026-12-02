
drop policy if exists properties_public_read_approved on public.properties;
drop policy if exists properties_read_own_or_admin on public.properties;
create policy properties_public_read_approved on public.properties
for select to anon using (status='approved');
create policy properties_authenticated_read on public.properties
for select to authenticated using (
 status='approved' or submitted_by=(select auth.uid()) or (select public.is_admin())
);
