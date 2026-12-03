-- Portable schema guard only. The original one-time dev admin promotion is intentionally excluded.
-- Bootstrap an administrator separately after creating a confirmed Auth user; see supabase/manual/.
create or replace function public.prevent_profile_role_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_first_admin_bootstrap boolean := false;
begin
  if new.role is distinct from old.role then
    v_first_admin_bootstrap :=
      current_user = 'postgres'
      and current_setting('app.first_admin_bootstrap_target', true) = new.id::text
      and old.role = 'customer'
      and not exists (
        select 1 from public.profiles p where p.role = 'admin'
      );

    if not v_first_admin_bootstrap then
      if current_setting('app.role_change_target', true) is distinct from new.id::text
         or current_setting('app.role_change_actor', true) is distinct from auth.uid()::text
         or not public.is_admin() then
        raise exception 'Role changes must use the authorised administrator function';
      end if;
    end if;
  end if;
  return new;
end;
$function$;
