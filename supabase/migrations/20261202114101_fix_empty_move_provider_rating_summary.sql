create or replace function public.refresh_move_provider_rating_summary()
returns trigger
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_count integer;
  v_average numeric;
begin
  if new.reviewee_type='provider' and new.provider_id is not null then
    select count(*)::integer, round(avg(overall_rating)::numeric,2)
      into v_count, v_average
    from public.move_reviews
    where provider_id=new.provider_id
      and reviewee_type='provider'
      and moderation_status='visible';

    if v_count=0 then
      delete from public.move_provider_rating_summary
      where provider_id=new.provider_id;
    else
      insert into public.move_provider_rating_summary(provider_id,average_rating,review_count,updated_at)
      values(new.provider_id,v_average,v_count,pg_catalog.now())
      on conflict(provider_id) do update
        set average_rating=excluded.average_rating,
            review_count=excluded.review_count,
            updated_at=excluded.updated_at;
    end if;
  end if;
  return new;
end;
$function$;