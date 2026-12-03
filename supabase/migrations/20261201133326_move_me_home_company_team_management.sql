
create table if not exists public.move_provider_staff (
 id uuid primary key default gen_random_uuid(),
 provider_id uuid not null references public.move_providers(id) on delete cascade,
 full_name text not null check (char_length(btrim(full_name)) between 2 and 160),
 phone text not null check (char_length(btrim(phone)) between 7 and 30),
 staff_role text not null check (staff_role in ('manager','driver','loader','packer','helper')),
 id_document_path text not null,
 driver_licence_path text,
 status text not null default 'pending' check (status in ('pending','verified','rejected','suspended')),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.move_booking_staff_assignments (
 id uuid primary key default gen_random_uuid(),
 booking_id uuid not null references public.move_bookings(id) on delete cascade,
 provider_id uuid not null references public.move_providers(id) on delete restrict,
 staff_id uuid not null references public.move_provider_staff(id) on delete restrict,
 assigned_by uuid not null references public.profiles(id) on delete restrict,
 assignment_status text not null default 'assigned' check (assignment_status in ('assigned','completed','removed')),
 created_at timestamptz not null default now(),
 unique(booking_id,staff_id)
);
create index if not exists move_provider_staff_provider_idx on public.move_provider_staff(provider_id,status);
create index if not exists move_booking_staff_booking_idx on public.move_booking_staff_assignments(booking_id);
create index if not exists move_booking_staff_staff_idx on public.move_booking_staff_assignments(staff_id);
alter table public.move_provider_staff enable row level security;
alter table public.move_booking_staff_assignments enable row level security;

create policy move_provider_staff_owner_admin_read on public.move_provider_staff
for select to authenticated using (
 (select public.is_admin()) or exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
);
create policy move_provider_staff_company_owner_insert on public.move_provider_staff
for insert to authenticated with check (
 status='pending' and exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()) and p.provider_type='company'
 )
);
create policy move_provider_staff_owner_admin_update on public.move_provider_staff
for update to authenticated using (
 (select public.is_admin()) or exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
) with check (
 (select public.is_admin()) or exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
);

create policy move_booking_staff_provider_admin_read on public.move_booking_staff_assignments
for select to authenticated using (
 (select public.is_admin()) or exists (
  select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid())
 )
);
create policy move_booking_staff_provider_insert on public.move_booking_staff_assignments
for insert to authenticated with check (
 assigned_by=(select auth.uid())
 and exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()) and p.provider_type='company')
 and exists (select 1 from public.move_bookings b where b.id=booking_id and b.provider_id=provider_id and b.booking_status in ('confirmed','provider_en_route','in_progress'))
 and exists (select 1 from public.move_provider_staff s where s.id=staff_id and s.provider_id=provider_id and s.status='verified')
);
create policy move_booking_staff_provider_update on public.move_booking_staff_assignments
for update to authenticated using (
 (select public.is_admin()) or exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
) with check (
 (select public.is_admin()) or exists (select 1 from public.move_providers p where p.id=provider_id and p.owner_user_id=(select auth.uid()))
);

create or replace function public.guard_move_provider_staff()
returns trigger language plpgsql set search_path = '' as $$
begin
 if tg_op='INSERT' and not coalesce(public.is_admin(),false) and new.status<>'pending' then
  raise exception 'New company team members must be pending verification';
 end if;
 if tg_op='UPDATE' and new.status is distinct from old.status and not coalesce(public.is_admin(),false) then
  raise exception 'Only KAA NAMI administrators can verify team members';
 end if;
 return new;
end;
$$;
revoke all on function public.guard_move_provider_staff() from public,anon,authenticated;
create trigger guard_move_provider_staff before insert or update on public.move_provider_staff
for each row execute function public.guard_move_provider_staff();

revoke all on public.move_provider_staff,public.move_booking_staff_assignments from anon,authenticated;
grant select,insert on public.move_provider_staff to authenticated;
grant update (full_name,phone,staff_role,id_document_path,driver_licence_path) on public.move_provider_staff to authenticated;
grant update (status) on public.move_provider_staff to authenticated;
grant select,insert,update on public.move_booking_staff_assignments to authenticated;
