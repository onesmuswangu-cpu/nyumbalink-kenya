create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  submitted_by uuid not null references public.profiles(id) on delete restrict,
  title text not null check (char_length(btrim(title)) between 3 and 160),
  description text,
  property_type text not null check (property_type in ('Single room','Bedsitter','1 bedroom','2 bedroom','3 bedroom','Other')),
  county text not null check (char_length(btrim(county)) between 2 and 80),
  town text not null check (char_length(btrim(town)) between 2 and 100),
  neighbourhood text,
  monthly_rent numeric(12,2) not null check (monthly_rent > 0),
  bedrooms integer not null default 0 check (bedrooms >= 0 and bedrooms <= 30),
  bathrooms integer not null default 0 check (bathrooms >= 0 and bathrooms <= 30),
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  photo_urls text[] not null default '{}',
  created_at timestamptz not null default now()
);
alter table public.properties enable row level security;
drop policy if exists properties_public_read_approved on public.properties;
create policy properties_public_read_approved on public.properties for select to anon, authenticated using (status = 'approved');
drop policy if exists properties_read_own_or_admin on public.properties;
create policy properties_read_own_or_admin on public.properties for select to authenticated using (submitted_by = (select auth.uid()) or (select public.is_admin()));
drop policy if exists properties_insert_own_pending on public.properties;
create policy properties_insert_own_pending on public.properties for insert to authenticated with check (submitted_by = (select auth.uid()) and status = 'pending');
revoke all on table public.properties from anon, authenticated;
grant select on table public.properties to anon, authenticated;
grant insert on table public.properties to authenticated;
create or replace function public.admin_set_property_status(p_property_id uuid, p_status text)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not coalesce(public.is_admin(), false) then raise exception 'Admin access required'; end if;
  if p_status not in ('approved','rejected') then raise exception 'Invalid property status'; end if;
  update public.properties set status = p_status where id = p_property_id and status = 'pending';
  return found;
end;
$$;
revoke all on function public.admin_set_property_status(uuid,text) from public, anon;
grant execute on function public.admin_set_property_status(uuid,text) to authenticated;
