
drop policy if exists move_requests_customer_update on public.move_requests;
create policy move_requests_customer_or_admin_update on public.move_requests
for update to authenticated
using (
 ((customer_id=(select auth.uid())) and status in ('draft','open','quoted'))
 or (select public.is_admin())
)
with check (
 ((customer_id=(select auth.uid())) and status in ('draft','open','quoted','assigned','cancelled'))
 or (select public.is_admin())
);
grant update (status,updated_at) on public.move_requests to authenticated;
