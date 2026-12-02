
drop policy if exists tenant_service_payments_admin_read on public.tenant_service_payments;
create policy tenant_service_payments_admin_read on public.tenant_service_payments
for select to authenticated using ((select public.is_admin()));
grant select on public.tenant_service_payments to authenticated;
