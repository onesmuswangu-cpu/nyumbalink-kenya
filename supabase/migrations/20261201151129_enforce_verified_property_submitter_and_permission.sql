drop policy if exists "properties_insert_own_pending" on public.properties;

create policy "properties_insert_own_pending"
on public.properties
for insert
to authenticated
with check (
  submitted_by = (select auth.uid())
  and status = 'pending'
  and permission_confirmed is true
  and (
    (
      source_type = 'owner'
      and exists (
        select 1
        from public.profiles p
        join public.landlord_applications a on a.user_id = p.id
        where p.id = (select auth.uid())
          and p.role = 'landlord'
          and a.status = 'approved'
      )
    )
    or
    (
      source_type = 'community_scout'
      and exists (
        select 1
        from public.profiles p
        join public.contributor_applications a on a.user_id = p.id
        where p.id = (select auth.uid())
          and p.role = 'contributor'
          and a.status = 'approved'
      )
    )
  )
);