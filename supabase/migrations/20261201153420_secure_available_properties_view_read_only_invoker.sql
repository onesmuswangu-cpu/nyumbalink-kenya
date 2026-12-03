
alter view public.available_properties set (security_invoker = true);
revoke all on table public.available_properties from anon, authenticated;
grant select on table public.available_properties to anon, authenticated;
