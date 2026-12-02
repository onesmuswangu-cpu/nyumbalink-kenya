
create table if not exists public.move_review_reports (
 id uuid primary key default gen_random_uuid(),
 review_id uuid not null references public.move_reviews(id) on delete cascade,
 reporter_id uuid not null references public.profiles(id) on delete restrict,
 reason text not null check (reason in ('false_information','abusive','conflict_of_interest','irrelevant','other')),
 details text not null check (char_length(btrim(details)) between 10 and 2000),
 status text not null default 'open' check (status in ('open','under_review','resolved','rejected')),
 admin_notes text,
 reviewed_by uuid references public.profiles(id),
 reviewed_at timestamptz,
 created_at timestamptz not null default now(),
 unique(review_id,reporter_id)
);
create index if not exists move_review_reports_review_idx on public.move_review_reports(review_id,status);
alter table public.move_review_reports enable row level security;

create policy move_review_reports_participant_read on public.move_review_reports
for select to authenticated using (
 reporter_id=(select auth.uid()) or (select public.is_admin()) or exists (
  select 1 from public.move_reviews r join public.move_bookings b on b.id=r.booking_id
  where r.id=review_id and (
   b.customer_id=(select auth.uid()) or exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   )
  )
 )
);
create policy move_review_reports_participant_insert on public.move_review_reports
for insert to authenticated with check (
 reporter_id=(select auth.uid()) and status='open' and exists (
  select 1 from public.move_reviews r join public.move_bookings b on b.id=r.booking_id
  where r.id=review_id and (
   b.customer_id=(select auth.uid()) or exists (
    select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())
   )
  )
 )
);
create policy move_review_reports_admin_update on public.move_review_reports
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

create policy move_reviews_admin_update on public.move_reviews
for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));

create or replace function public.guard_move_review_update()
returns trigger language plpgsql set search_path = '' as $$
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Only KAA NAMI can moderate reviews'; end if;
 return new;
end;
$$;
revoke all on function public.guard_move_review_update() from public,anon,authenticated;
drop trigger if exists guard_move_review_update on public.move_reviews;
create trigger guard_move_review_update before update on public.move_reviews
for each row execute function public.guard_move_review_update();

revoke all on public.move_review_reports from anon,authenticated;
grant select,insert on public.move_review_reports to authenticated;
grant update (status,admin_notes,reviewed_by,reviewed_at) on public.move_review_reports to authenticated;
grant update (moderation_status) on public.move_reviews to authenticated;
