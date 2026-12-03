-- Privacy-first, opt-in public website analytics.
create table public.site_analytics_events (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null,
  page_path text not null,
  page_type text not null check (page_type in ('rental','moving','other')),
  source text not null default 'direct',
  created_at timestamptz not null default now(),
  constraint site_analytics_path_safe check (
    length(page_path) between 1 and 300
    and left(page_path, 1) = '/'
    and position('?' in page_path) = 0
    and position('#' in page_path) = 0
    and position('..' in page_path) = 0
  ),
  constraint site_analytics_source_safe check (length(source) between 1 and 100)
);
alter table public.site_analytics_events enable row level security;
revoke all on table public.site_analytics_events from anon, authenticated;
create index site_analytics_events_created_at_idx on public.site_analytics_events (created_at desc);
create index site_analytics_events_session_created_idx on public.site_analytics_events (session_id, created_at desc);
create index site_analytics_events_path_created_idx on public.site_analytics_events (page_path, created_at desc);

create or replace function public.track_site_view(
  p_session_id uuid,
  p_page_path text,
  p_source text default 'direct'
) returns boolean
language plpgsql security definer set search_path = ''
as $function$
declare
  v_page_type text;
  v_source text;
  v_inserted uuid;
begin
  if p_session_id is null or p_page_path is null or length(p_page_path) > 300
     or left(p_page_path, 1) <> '/' or position('?' in p_page_path) > 0
     or position('#' in p_page_path) > 0 or position('..' in p_page_path) > 0 then
    return false;
  end if;
  v_page_type := case
    when p_page_path ilike '%move-me-home%' then 'moving'
    when p_page_path in ('/','/index.html') then 'rental'
    else 'other'
  end;
  v_source := left(regexp_replace(coalesce(p_source, 'direct'), '[^a-zA-Z0-9._:-]', '', 'g'), 100);
  if v_source = '' then v_source := 'direct'; end if;
  insert into public.site_analytics_events (session_id, page_path, page_type, source)
  select p_session_id, p_page_path, v_page_type, v_source
  where (select count(*) from public.site_analytics_events e
         where e.session_id = p_session_id and e.created_at > now() - interval '24 hours') < 100
    and not exists (
      select 1 from public.site_analytics_events e
      where e.session_id = p_session_id and e.page_path = p_page_path
        and e.created_at > now() - interval '30 minutes'
    )
  returning id into v_inserted;
  return v_inserted is not null;
end;
$function$;
revoke all on function public.track_site_view(uuid,text,text) from public, anon, authenticated;
grant execute on function public.track_site_view(uuid,text,text) to anon, authenticated;

create or replace function public.admin_get_site_analytics(p_days integer default 30)
returns jsonb
language plpgsql security definer set search_path = ''
as $function$
declare
  v_days integer := greatest(1, least(coalesce(p_days, 30), 90));
  v_result jsonb;
begin
  if not coalesce(public.is_admin(), false) then
    raise exception 'Admin access required';
  end if;
  select jsonb_build_object(
    'period_days', v_days,
    'total_views', (select count(*) from public.site_analytics_events e where e.created_at >= now() - make_interval(days => v_days)),
    'unique_visitors', (select count(distinct e.session_id) from public.site_analytics_events e where e.created_at >= now() - make_interval(days => v_days)),
    'rental_views', (select count(*) from public.site_analytics_events e where e.page_type = 'rental' and e.created_at >= now() - make_interval(days => v_days)),
    'moving_views', (select count(*) from public.site_analytics_events e where e.page_type = 'moving' and e.created_at >= now() - make_interval(days => v_days)),
    'top_pages', coalesce((
      select jsonb_agg(jsonb_build_object('path', q.page_path, 'views', q.views) order by q.views desc)
      from (select e.page_path, count(*) as views from public.site_analytics_events e
            where e.created_at >= now() - make_interval(days => v_days)
            group by e.page_path order by count(*) desc limit 10) q
    ), '[]'::jsonb),
    'sources', coalesce((
      select jsonb_agg(jsonb_build_object('source', q.source, 'views', q.views) order by q.views desc)
      from (select e.source, count(*) as views from public.site_analytics_events e
            where e.created_at >= now() - make_interval(days => v_days)
            group by e.source order by count(*) desc limit 10) q
    ), '[]'::jsonb),
    'daily', coalesce((
      select jsonb_agg(jsonb_build_object('date', q.day, 'views', q.views) order by q.day)
      from (select (e.created_at at time zone 'Africa/Nairobi')::date::text as day, count(*) as views
            from public.site_analytics_events e
            where e.created_at >= now() - make_interval(days => v_days)
            group by (e.created_at at time zone 'Africa/Nairobi')::date
            order by (e.created_at at time zone 'Africa/Nairobi')::date) q
    ), '[]'::jsonb)
  ) into v_result;
  return v_result;
end;
$function$;
revoke all on function public.admin_get_site_analytics(integer) from public, anon, authenticated;
grant execute on function public.admin_get_site_analytics(integer) to authenticated;
