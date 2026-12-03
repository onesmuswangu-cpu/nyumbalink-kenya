
-- KAA NAMI development-only schema baseline. No production records are copied.
create extension if not exists pgcrypto;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  created_at timestamptz default now(),
  role text not null default 'customer'
    check (role in ('customer','landlord','contributor','admin'))
);

create table public.role_change_audit (
  id uuid primary key default gen_random_uuid(),
  target_user_id uuid not null references public.profiles(id),
  actor_admin_id uuid not null references public.profiles(id),
  old_role text not null,
  new_role text not null,
  reason text not null,
  created_at timestamptz not null default now()
);

create table public.contributor_applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.profiles(id) on delete cascade,
  full_name text not null,
  phone text not null,
  counties text[] not null default '{}',
  areas text not null,
  experience text,
  status text not null default 'pending'
    check (status in ('pending','approved','rejected')),
  admin_notes text,
  created_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by uuid references public.profiles(id)
);

create table public.house_requests (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references auth.users(id) on delete cascade,
  preferred_location text not null,
  budget numeric not null check (budget > 0),
  property_type text not null,
  move_in_date text,
  requirements text,
  status text default 'open'
    check (status in ('open','matched','closed')),
  created_at timestamptz default now()
);

create table public.contributor_request_claims (
  id uuid primary key default gen_random_uuid(),
  house_request_id uuid not null references public.house_requests(id) on delete cascade,
  contributor_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'claimed'
    check (status in ('claimed','submitted','completed','released')),
  claimed_at timestamptz not null default now(),
  submitted_at timestamptz,
  updated_at timestamptz not null default now()
);

create unique index contributor_one_active_claim_per_request
  on public.contributor_request_claims(house_request_id)
  where status in ('claimed','submitted');
create index contributor_claims_user_status_idx
  on public.contributor_request_claims(contributor_id,status);

create table public.house_leads (
  id uuid primary key default gen_random_uuid(),
  claim_id uuid not null unique references public.contributor_request_claims(id) on delete cascade,
  submitted_by uuid not null references public.profiles(id) on delete cascade,
  property_title text not null check (char_length(trim(property_title)) between 3 and 160),
  county text not null check (char_length(trim(county)) between 2 and 80),
  town text not null check (char_length(trim(town)) between 2 and 100),
  neighbourhood text,
  property_type text not null,
  monthly_rent numeric not null check (monthly_rent > 0),
  landlord_name text,
  landlord_phone text,
  permission_confirmed boolean not null default false check (permission_confirmed = true),
  notes text,
  status text not null default 'submitted'
    check (status in ('submitted','under_review','verified','rejected','completed')),
  admin_notes text,
  created_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by uuid references public.profiles(id)
);

create table public.tenant_service_payments (
  id uuid primary key default gen_random_uuid(),
  house_lead_id uuid not null unique references public.house_leads(id),
  fee_amount numeric not null default 2000.00 check (fee_amount = 2000.00),
  currency text not null default 'KES' check (currency = 'KES'),
  payment_status text not null default 'pending'
    check (payment_status in ('pending','processing','paid','failed','cancelled','refunded')),
  created_at timestamptz not null default now(),
  payment_provider text,
  provider_reference text unique,
  paid_at timestamptz,
  verified_at timestamptz,
  verified_by uuid references public.profiles(id),
  updated_at timestamptz not null default now()
);

create table public.commissions (
  id uuid primary key default gen_random_uuid(),
  contributor_id uuid not null references public.profiles(id),
  referral_id uuid,
  amount numeric not null,
  payment_status text default 'pending',
  created_at timestamptz default now(),
  house_lead_id uuid references public.house_leads(id),
  service_payment_id uuid unique references public.tenant_service_payments(id),
  commission_rate numeric not null default 30.00,
  commission_type text not null default 'house_finding',
  approved_at timestamptz,
  approved_by uuid references public.profiles(id),
  paid_at timestamptz,
  payout_reference text,
  admin_notes text,
  paid_by uuid references public.profiles(id)
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=''
as $fn$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'admin'
  );
$fn$;

create or replace function public.prevent_profile_role_change()
returns trigger language plpgsql security definer set search_path=''
as $fn$
begin
  if new.role is distinct from old.role then
    if current_setting('app.role_change_target',true) is distinct from new.id::text
       or current_setting('app.role_change_actor',true) is distinct from auth.uid()::text
       or not public.is_admin() then
      raise exception 'Role changes must use the authorised administrator function';
    end if;
  end if;
  return new;
end;
$fn$;

create trigger protect_profile_role
before update on public.profiles
for each row execute function public.prevent_profile_role_change();

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=''
as $fn$
begin
  insert into public.profiles(id,full_name,phone,role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name',''),
    coalesce(new.raw_user_meta_data->>'phone',''),
    'customer'
  ) on conflict (id) do nothing;
  return new;
end;
$fn$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

create or replace function public.create_contributor_commission()
returns trigger language plpgsql security definer set search_path=''
as $fn$
declare v_contributor_id uuid;
begin
  if new.payment_status='paid' and new.verified_at is not null
     and (old.payment_status is distinct from 'paid' or old.verified_at is null) then
    select submitted_by into v_contributor_id
    from public.house_leads where id=new.house_lead_id;
    if v_contributor_id is null then
      raise exception 'Contributor not found for house lead.';
    end if;
    insert into public.commissions(
      contributor_id,amount,payment_status,house_lead_id,service_payment_id,
      commission_rate,commission_type
    ) values (
      v_contributor_id,round(new.fee_amount*0.30,2),'pending',new.house_lead_id,
      new.id,30.00,'house_finding'
    ) on conflict (service_payment_id) do nothing;
  end if;
  return new;
end;
$fn$;

create trigger create_commission_after_payment
after update of payment_status,verified_at on public.tenant_service_payments
for each row execute function public.create_contributor_commission();

alter table public.profiles enable row level security;
alter table public.role_change_audit enable row level security;
alter table public.contributor_applications enable row level security;
alter table public.house_requests enable row level security;
alter table public.contributor_request_claims enable row level security;
alter table public.house_leads enable row level security;
alter table public.tenant_service_payments enable row level security;
alter table public.commissions enable row level security;

revoke all on public.profiles,public.role_change_audit,public.contributor_applications,
 public.house_requests,public.contributor_request_claims,public.house_leads,
 public.tenant_service_payments,public.commissions from anon,authenticated;

grant select on public.profiles,public.role_change_audit,public.contributor_applications,
 public.house_requests,public.contributor_request_claims,public.house_leads,
 public.commissions to authenticated;

create policy profiles_read_own_or_admin on public.profiles
for select to authenticated using (id=(select auth.uid()) or (select public.is_admin()));

create policy role_audit_admin_read on public.role_change_audit
for select to authenticated using ((select public.is_admin()));

create policy contributor_applications_insert_own_pending on public.contributor_applications
for insert to authenticated with check (user_id=(select auth.uid()) and status='pending');
create policy contributor_applications_read_own_or_admin on public.contributor_applications
for select to authenticated using (user_id=(select auth.uid()) or (select public.is_admin()));

create policy house_requests_read_customer_or_approved_contributor on public.house_requests
for select to authenticated using (
  customer_id=(select auth.uid())
  or (status='open' and exists (
    select 1 from public.contributor_applications a
    where a.user_id=(select auth.uid()) and a.status='approved'
  ))
);

create policy claims_read_own_or_admin on public.contributor_request_claims
for select to authenticated using (
  contributor_id=(select auth.uid()) or (select public.is_admin())
);

create policy leads_read_submitter_or_admin on public.house_leads
for select to authenticated using (
  submitted_by=(select auth.uid()) or (select public.is_admin())
);

create policy commissions_read_contributor_or_admin on public.commissions
for select to authenticated using (
  contributor_id=(select auth.uid()) or (select public.is_admin())
);

grant execute on function public.is_admin() to authenticated;
