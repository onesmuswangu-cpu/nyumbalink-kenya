grant insert on table public.house_requests to authenticated;

create policy "house_requests_insert_own_open"
on public.house_requests
for insert
to authenticated
with check (
  customer_id = (select auth.uid())
  and status = 'open'
);