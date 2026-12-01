-- PROPOSAL ONLY — DO NOT RUN AGAINST PRODUCTION WITHOUT REVIEW/APPROVAL.
-- Intended for a separate Supabase development branch first.
-- Landlord onboarding plus tenant acceptance/payment/contact release.

begin;

-- 1) Landlord onboarding: a user cannot self-assign the landlord role.
create table public.landlord_applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.profiles(id) on delete cascade,
  full_name text not null check (char_length(trim(full_name)) between 2 and 120),
  phone text not null check (char_length(trim(phone)) between 7 and 30),
  county text not null check (char_length(trim(county)) between 2 and 80),
  areas text not null check (char_length(trim(areas)) between 2 and 500),
  relationship text not null check (relationship in ('owner','authorised_agent','property_manager')),
  permission_confirmed boolean not null default false check (permission_confirmed = true),
  proof_notes text,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  admin_notes text,
  created_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by uuid references public.profiles(id)
);

alter table public.landlord_applications enable row level security;
revoke all on public.landlord_applications from anon, authenticated;
grant select, insert on public.landlord_applications to authenticated;

create policy landlord_applications_insert_own_pending
on public.landlord_applications for insert to authenticated
with check ((select auth.uid()) = user_id and status = 'pending');

create policy landlord_applications_read_own_or_admin
on public.landlord_applications for select to authenticated
using ((select auth.uid()) = user_id or (select public.is_admin()));

create index landlord_applications_status_created_idx
on public.landlord_applications(status, created_at desc);

create or replace function public.admin_review_landlord_application(
  p_application_id uuid,
  p_status text,
  p_admin_notes text default null
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_admin uuid := auth.uid();
  v_user uuid;
  v_old_role text;
  v_rows integer;
begin
  if v_admin is null or not public.is_admin() then
    raise exception 'Administrator access required.';
  end if;
  if p_status not in ('approved','rejected') then
    raise exception 'Invalid application status.';
  end if;

  select a.user_id into v_user
  from public.landlord_applications a
  where a.id = p_application_id and a.status = 'pending'
  for update;
  if not found then
    raise exception 'Application not found or already reviewed.';
  end if;

  if p_status = 'approved' then
    select p.role into v_old_role
    from public.profiles p where p.id = v_user for update;
    if not found or v_old_role <> 'customer' then
      raise exception 'Only a customer account can be approved as a landlord.';
    end if;

    -- Satisfy the existing prevent_profile_role_change trigger.
    perform pg_catalog.set_config('app.role_change_target', v_user::text, true);
    perform pg_catalog.set_config('app.role_change_actor', v_admin::text, true);
    update public.profiles set role = 'landlord' where id = v_user;

    insert into public.role_change_audit
      (target_user_id, actor_admin_id, old_role, new_role, reason)
    values
      (v_user, v_admin, v_old_role, 'landlord',
       'Approved landlord application ' || p_application_id::text);

    perform pg_catalog.set_config('app.role_change_target', '', true);
    perform pg_catalog.set_config('app.role_change_actor', '', true);
  end if;

  update public.landlord_applications
  set status = p_status,
      admin_notes = nullif(pg_catalog.btrim(coalesce(p_admin_notes,'')), ''),
      reviewed_at = pg_catalog.now(),
      reviewed_by = v_admin
  where id = p_application_id and status = 'pending';

  get diagnostics v_rows = row_count;
  if v_rows = 0 then raise exception 'Application review did not update a row.'; end if;
  return true;
end;
$function$;

revoke all on function public.admin_review_landlord_application(uuid,text,text) from public, anon;
grant execute on function public.admin_review_landlord_application(uuid,text,text) to authenticated;

-- 2) Tenant accepts only after the contributor's lead is verified.
-- The old trigger created a payment merely when a lead became completed.
-- Completion now happens only after the accepted payment is verified.
drop trigger if exists create_payment_after_lead_completion on public.house_leads;

alter table public.tenant_service_payments
  add column accepted_at timestamptz;

-- Return property details without landlord name/phone. A payment row may not
-- exist until the customer explicitly accepts the verified introduction.
create or replace function public.customer_get_verified_introductions()
returns table (
  lead_id uuid,
  payment_id uuid,
  property_title text,
  county text,
  town text,
  neighbourhood text,
  property_type text,
  monthly_rent numeric,
  fee_amount numeric,
  currency text,
  payment_status text,
  accepted_at timestamptz,
  verified_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $function$
  select l.id, p.id, l.property_title, l.county, l.town,
         l.neighbourhood, l.property_type, l.monthly_rent,
         coalesce(p.fee_amount, 2000.00),
         coalesce(p.currency, 'KES'),
         coalesce(p.payment_status, 'not_accepted'),
         p.accepted_at, p.verified_at
  from public.house_leads l
  join public.contributor_request_claims c on c.id = l.claim_id
  join public.house_requests r on r.id = c.house_request_id
  left join public.tenant_service_payments p on p.house_lead_id = l.id
  where r.customer_id = (select auth.uid())
    and l.status in ('verified','completed')
  order by l.reviewed_at desc nulls last;
$function$;

create or replace function public.customer_accept_service_introduction(p_lead_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user uuid := auth.uid();
  v_payment_id uuid;
begin
  if v_user is null then raise exception 'Please log in first.'; end if;

  perform 1
  from public.house_leads l
  join public.contributor_request_claims c on c.id = l.claim_id
  join public.house_requests r on r.id = c.house_request_id
  where l.id = p_lead_id
    and r.customer_id = v_user
    and l.status = 'verified'
  for update of l;

  if not found then
    raise exception 'Verified introduction not found or does not belong to you.';
  end if;

  select p.id into v_payment_id
  from public.tenant_service_payments p
  where p.house_lead_id = p_lead_id
  for update;

  if v_payment_id is not null then
    update public.tenant_service_payments
    set accepted_at = coalesce(accepted_at, pg_catalog.now()),
        updated_at = pg_catalog.now()
    where id = v_payment_id
      and payment_status = 'pending';
    return v_payment_id;
  end if;

  insert into public.tenant_service_payments
    (house_lead_id, fee_amount, currency, payment_status, accepted_at)
  values
    (p_lead_id, 2000.00, 'KES', 'pending', pg_catalog.now())
  returning id into v_payment_id;

  return v_payment_id;
end;
$function$;

create or replace function public.customer_submit_service_payment_reference(
  p_payment_id uuid,
  p_provider text,
  p_reference text
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user uuid := auth.uid();
  v_rows integer;
begin
  if v_user is null then raise exception 'Please log in first.'; end if;
  if char_length(pg_catalog.btrim(coalesce(p_provider,''))) not between 2 and 40
     or char_length(pg_catalog.btrim(coalesce(p_reference,''))) not between 5 and 100 then
    raise exception 'Enter a valid payment provider and transaction reference.';
  end if;

  update public.tenant_service_payments p
  set payment_provider = pg_catalog.btrim(p_provider),
      provider_reference = pg_catalog.btrim(p_reference),
      payment_status = 'processing',
      updated_at = pg_catalog.now()
  from public.house_leads l
  join public.contributor_request_claims c on c.id = l.claim_id
  join public.house_requests r on r.id = c.house_request_id
  where p.id = p_payment_id
    and p.house_lead_id = l.id
    and r.customer_id = v_user
    and l.status = 'verified'
    and p.accepted_at is not null
    and p.payment_status = 'pending'
    and p.verified_at is null;

  get diagnostics v_rows = row_count;
  if v_rows = 0 then
    raise exception 'Payment is not awaiting a reference or does not belong to you.';
  end if;
  return true;
end;
$function$;

create or replace function public.customer_get_paid_introduction_contact(p_payment_id uuid)
returns table (landlord_name text, landlord_phone text)
language sql
stable
security definer
set search_path = ''
as $function$
  select l.landlord_name, l.landlord_phone
  from public.tenant_service_payments p
  join public.house_leads l on l.id = p.house_lead_id
  join public.contributor_request_claims c on c.id = l.claim_id
  join public.house_requests r on r.id = c.house_request_id
  where p.id = p_payment_id
    and r.customer_id = (select auth.uid())
    and l.status = 'completed'
    and p.accepted_at is not null
    and p.payment_status = 'paid'
    and p.verified_at is not null;
$function$;

-- 3) Only the admin can verify the exact reference submitted by the tenant.
-- This also completes the lead/request after payment, which triggers the
-- existing commission function (30% = KSh 600 on the KSh 2,000 fee).
create or replace function public.admin_verify_tenant_service_payment(
  p_payment_id uuid,
  p_provider text,
  p_reference text
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_admin uuid := auth.uid();
  v_lead_id uuid;
  v_claim_id uuid;
  v_request_id uuid;
  v_rows integer;
begin
  if v_admin is null or not public.is_admin() then
    raise exception 'Administrator access required.';
  end if;

  select p.house_lead_id, l.claim_id, c.house_request_id
  into v_lead_id, v_claim_id, v_request_id
  from public.tenant_service_payments p
  join public.house_leads l on l.id = p.house_lead_id
  join public.contributor_request_claims c on c.id = l.claim_id
  where p.id = p_payment_id
    and p.accepted_at is not null
    and p.payment_status = 'processing'
    and p.verified_at is null
    and p.payment_provider = pg_catalog.btrim(coalesce(p_provider,''))
    and p.provider_reference = pg_catalog.btrim(coalesce(p_reference,''))
    and l.status = 'verified'
  for update of p, l, c;

  if not found then
    raise exception 'Accepted payment reference not found, lead not verified, or already processed.';
  end if;

  update public.tenant_service_payments
  set payment_status = 'paid',
      paid_at = pg_catalog.now(),
      verified_at = pg_catalog.now(),
      verified_by = v_admin,
      updated_at = pg_catalog.now()
  where id = p_payment_id and payment_status = 'processing' and verified_at is null;

  get diagnostics v_rows = row_count;
  if v_rows = 0 then raise exception 'Payment could not be verified.'; end if;

  update public.house_leads set status = 'completed'
  where id = v_lead_id and status = 'verified';
  update public.contributor_request_claims set status = 'completed', updated_at = pg_catalog.now()
  where id = v_claim_id and status in ('claimed','submitted');
  update public.house_requests set status = 'matched'
  where id = v_request_id and status = 'open';

  return true;
end;
$function$;

-- 4) Leads can only be verified/rejected by admin. Completion happens after
-- the accepted payment is verified, not before the tenant chooses to proceed.
create or replace function public.admin_review_house_lead(
  p_lead_id uuid,
  p_status text,
  p_admin_notes text default null
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_admin uuid := auth.uid();
  v_claim_id uuid;
  v_lead_status text;
  v_rows integer;
begin
  if v_admin is null or not public.is_admin() then
    raise exception 'Admin access required.';
  end if;
  if p_status is null or p_status not in ('verified','rejected') then
    raise exception 'Invalid lead status.';
  end if;

  select l.claim_id, l.status into v_claim_id, v_lead_status
  from public.house_leads l
  where l.id = p_lead_id
  for update;

  if not found then raise exception 'House lead not found.'; end if;

  update public.house_leads
  set status = p_status,
      admin_notes = nullif(pg_catalog.btrim(coalesce(p_admin_notes,'')), ''),
      reviewed_at = pg_catalog.now(),
      reviewed_by = v_admin
  where id = p_lead_id
    and status in ('submitted','under_review','verified');

  get diagnostics v_rows = row_count;
  if v_rows = 0 then raise exception 'Lead has already been rejected or completed.'; end if;

  if p_status = 'rejected' then
    update public.contributor_request_claims
    set status = 'released', updated_at = pg_catalog.now()
    where id = v_claim_id and status in ('claimed','submitted');

    -- If a tenant accepted/submitted a reference but the landlord can no
    -- longer confirm, stop verification and leave no payable introduction.
    update public.tenant_service_payments
    set payment_status = 'cancelled', updated_at = pg_catalog.now()
    where house_lead_id = p_lead_id
      and payment_status in ('pending','processing')
      and verified_at is null;
  end if;

  return true;
end;
$function$;

-- All customer RPCs require authenticated sessions; no anonymous access.
revoke all on function public.admin_review_landlord_application(uuid,text,text) from public, anon;
revoke all on function public.customer_get_verified_introductions() from public, anon;
revoke all on function public.customer_accept_service_introduction(uuid) from public, anon;
revoke all on function public.customer_submit_service_payment_reference(uuid,text,text) from public, anon;
revoke all on function public.customer_get_paid_introduction_contact(uuid) from public, anon;
revoke all on function public.admin_verify_tenant_service_payment(uuid,text,text) from public, anon;
revoke all on function public.admin_review_house_lead(uuid,text,text) from public, anon;

grant execute on function public.admin_review_landlord_application(uuid,text,text) to authenticated;
grant execute on function public.customer_get_verified_introductions() to authenticated;
grant execute on function public.customer_accept_service_introduction(uuid) to authenticated;
grant execute on function public.customer_submit_service_payment_reference(uuid,text,text) to authenticated;
grant execute on function public.customer_get_paid_introduction_contact(uuid) to authenticated;
grant execute on function public.admin_verify_tenant_service_payment(uuid,text,text) to authenticated;
grant execute on function public.admin_review_house_lead(uuid,text,text) to authenticated;

commit;

-- Review and test on a Supabase development branch before production.
-- Configure the official KAA NAMI Paybill/Till or Daraja STK Push before
-- enabling the frontend PAYMENT_CHANNEL_CONFIGURED flag.
