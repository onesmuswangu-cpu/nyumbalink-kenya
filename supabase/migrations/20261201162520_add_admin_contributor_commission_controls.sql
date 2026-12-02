
create unique index if not exists commissions_payout_reference_unique
on public.commissions (payout_reference)
where payout_reference is not null;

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
  if p_decision not in ('approve','reject') then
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

create or replace function public.admin_mark_contributor_commission_paid(
  p_commission_id uuid,
  p_payout_reference text
) returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin uuid := auth.uid();
  v_ref text := pg_catalog.btrim(coalesce(p_payout_reference,''));
  v_rows integer;
begin
  if v_admin is null or not public.is_admin() then
    raise exception 'Administrator access required.';
  end if;
  if pg_catalog.length(v_ref) not between 5 and 120 then
    raise exception 'Enter a valid payout reference (5–120 characters).';
  end if;
  update public.commissions
  set payment_status='paid',
      paid_at=pg_catalog.now(),
      paid_by=v_admin,
      payout_reference=v_ref
  where id=p_commission_id
    and payment_status='approved'
    and approved_at is not null
    and approved_by is not null;
  get diagnostics v_rows=row_count;
  if v_rows=0 then
    raise exception 'Only an approved, unpaid commission can be marked paid.';
  end if;
  return true;
exception
  when unique_violation then
    raise exception 'This payout reference has already been used.';
end;
$$;

revoke all on function public.admin_review_contributor_commission(uuid,text,text) from public, anon;
revoke all on function public.admin_mark_contributor_commission_paid(uuid,text) from public, anon;
grant execute on function public.admin_review_contributor_commission(uuid,text,text) to authenticated;
grant execute on function public.admin_mark_contributor_commission_paid(uuid,text) to authenticated;
