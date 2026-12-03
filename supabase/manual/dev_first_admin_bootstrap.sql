-- MANUAL, DEVELOPMENT-ONLY first-admin bootstrap.
-- Never run this script against production.
-- 1) Create the intended Auth user in the isolated development project.
-- 2) Confirm that user's email.
-- 3) Replace the all-zero UUID below with that user's Auth UUID.
-- 4) Run once in the Supabase SQL editor as postgres.
-- The script refuses to run if an admin already exists or the target is not confirmed.

do $$
declare
  v_target uuid := '00000000-0000-0000-0000-000000000000';
  v_rows integer;
begin
  if current_user <> 'postgres' then
    raise exception 'Development SQL-editor access required.';
  end if;
  if v_target = '00000000-0000-0000-0000-000000000000'::uuid then
    raise exception 'Replace the placeholder with the confirmed development Auth user UUID.';
  end if;
  if not exists (
    select 1 from auth.users
    where id = v_target and email_confirmed_at is not null
  ) then
    raise exception 'Target must be an existing email-confirmed Auth user.';
  end if;
  if exists (select 1 from public.profiles where role = 'admin') then
    raise exception 'An administrator already exists; bootstrap is closed.';
  end if;

  perform pg_catalog.set_config('app.first_admin_bootstrap_target', v_target::text, true);
  update public.profiles
  set role = 'admin'
  where id = v_target and role = 'customer';
  get diagnostics v_rows = row_count;
  if v_rows <> 1 then
    raise exception 'Could not promote exactly one customer profile.';
  end if;

  insert into public.role_change_audit
    (target_user_id, actor_admin_id, old_role, new_role, reason)
  values
    (v_target, v_target, 'customer', 'admin',
     'One-time first administrator bootstrap for isolated development project');

  perform pg_catalog.set_config('app.first_admin_bootstrap_target', '', true);
end;
$$;
