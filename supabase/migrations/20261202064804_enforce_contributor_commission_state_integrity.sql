
alter table public.commissions
  alter column payment_status set default 'pending',
  alter column payment_status set not null;

alter table public.commissions
  add constraint commissions_amount_positive_check check (amount > 0),
  add constraint commissions_rate_range_check check (commission_rate >= 0 and commission_rate <= 100),
  add constraint commissions_status_check check (payment_status in ('pending','approved','rejected','paid')),
  add constraint commissions_review_metadata_check check (
    payment_status='pending'
    or (approved_at is not null and approved_by is not null)
  ),
  add constraint commissions_paid_metadata_check check (
    payment_status<>'paid'
    or (paid_at is not null and paid_by is not null and payout_reference is not null and length(btrim(payout_reference)) >= 5)
  );

create or replace function public.admin_review_contributor_commission(
  p_commission_id uuid,
  p_decision text,
  p_admin_notes text default null
) returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin uuid := auth.uid();
  v_rows integer;
begin
  if v_admin is null or not public.is_admin() then
    raise exception 'Administrator access required.';
  end if;
  if p_decision is null or p_decision not in ('approve','reject') then
    raise exception 'Decision must be approve or reject.';
  end if;
  if p_decision='approve' then
    update public.commissions
    set payment_status='approved',
        approved_at=pg_catalog.now(),
        approved_by=v_admin,
        admin_notes=nullif(pg_catalog.btrim(coalesce(p_admin_notes,'')),'')
    where id=p_commission_id and payment_status='pending'
      and service_payment_id is not null;
  else
    update public.commissions
    set payment_status='rejected',
        approved_at=pg_catalog.now(),
        approved_by=v_admin,
        admin_notes=nullif(pg_catalog.btrim(coalesce(p_admin_notes,'')),'')
    where id=p_commission_id and payment_status='pending'
      and service_payment_id is not null;
  end if;
  get diagnostics v_rows=row_count;
  if v_rows=0 then
    raise exception 'Pending commission not found or already reviewed.';
  end if;
  return true;
end;
$$;

revoke all on function public.admin_review_contributor_commission(uuid,text,text) from public, anon;
grant execute on function public.admin_review_contributor_commission(uuid,text,text) to authenticated;
