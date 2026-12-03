
create table if not exists public.move_provider_rating_summary (
 provider_id uuid primary key references public.move_providers(id) on delete cascade,
 average_rating numeric(3,2) not null default 0 check (average_rating between 0 and 5),
 review_count integer not null default 0 check (review_count >= 0),
 updated_at timestamptz not null default now()
);
alter table public.move_provider_rating_summary enable row level security;
drop policy if exists move_provider_rating_summary_read on public.move_provider_rating_summary;
create policy move_provider_rating_summary_read on public.move_provider_rating_summary
for select to authenticated using (true);
revoke all on public.move_provider_rating_summary from anon,authenticated;
grant select on public.move_provider_rating_summary to authenticated;

create or replace function public.refresh_move_provider_rating_summary()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
 if new.reviewee_type='provider' and new.provider_id is not null then
  insert into public.move_provider_rating_summary(provider_id,average_rating,review_count,updated_at)
  select new.provider_id,round(avg(overall_rating)::numeric,2),count(*)::integer,now()
  from public.move_reviews
  where provider_id=new.provider_id and reviewee_type='provider' and moderation_status='visible'
  on conflict(provider_id) do update
   set average_rating=excluded.average_rating,review_count=excluded.review_count,updated_at=excluded.updated_at;
 end if;
 return new;
end;
$$;
revoke all on function public.refresh_move_provider_rating_summary() from public,anon,authenticated;
drop trigger if exists refresh_move_provider_rating_summary on public.move_reviews;
create trigger refresh_move_provider_rating_summary after insert or update of moderation_status on public.move_reviews
for each row execute function public.refresh_move_provider_rating_summary();
