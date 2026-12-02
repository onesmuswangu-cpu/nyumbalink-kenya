-- Allow admin approval to set the initial seven-day expiry for a community scout listing.
-- Keep contributor reconfirmation constrained to the existing approved listing.
create or replace function public.guard_community_property_reconfirmation()
returns trigger
language plpgsql
set search_path to ''
as $function$
begin
  if old.source_type <> 'community_scout' then
    return new;
  end if;

  if new.expires_at is distinct from old.expires_at
     or new.reconfirmed_at is distinct from old.reconfirmed_at
     or new.permission_confirmed is distinct from old.permission_confirmed then

    if coalesce(public.is_admin(), false)
       and old.status = 'pending'
       and new.status = 'approved'
       and new.source_type = old.source_type
       and new.submitted_by = old.submitted_by then
      if new.permission_confirmed is not true
         or new.available_from is null
         or coalesce(cardinality(new.photo_urls), 0) < 5
         or cardinality(new.photo_urls) > 10
         or new.expires_at is null
         or new.expires_at <= now()
         or new.expires_at > now() + interval '7 days 1 minute'
         or not exists (
           select 1 from public.property_private_contacts pc
           where pc.property_id = old.id
             and pc.submitted_by = old.submitted_by
         ) then
        raise exception 'Community listing is missing valid permission, availability, photos, private contact or initial expiry';
      end if;
      return new;
    end if;

    if not coalesce(public.is_admin(), false)
       and (select auth.uid()) is distinct from old.submitted_by then
      raise exception 'Only the listing scout or KAA NAMI admin can reconfirm this listing';
    end if;

    if new.status <> old.status
       or new.source_type <> old.source_type
       or new.submitted_by <> old.submitted_by then
      raise exception 'Reconfirmation cannot change listing ownership or review status';
    end if;

    if new.permission_confirmed is not true
       or new.expires_at is null
       or new.expires_at <= now()
       or new.expires_at > now() + interval '7 days 1 minute' then
      raise exception 'Reconfirmation must confirm availability and extend expiry by no more than 7 days';
    end if;
  end if;

  return new;
end;
$function$;
