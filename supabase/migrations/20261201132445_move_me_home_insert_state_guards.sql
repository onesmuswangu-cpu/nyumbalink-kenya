
drop policy if exists move_providers_insert_own_pending on public.move_providers;
create policy move_providers_insert_own_pending on public.move_providers
for insert to authenticated with check (
 owner_user_id=(select auth.uid()) and status='pending' and insurance_status in ('uninsured','pending_verification')
);

create or replace function public.guard_move_provider_profile_changes()
returns trigger language plpgsql set search_path = '' as $$
begin
 if tg_op='INSERT' then
  if not coalesce(public.is_admin(),false) and (new.status<>'pending' or new.insurance_status='insured') then
   raise exception 'New provider profiles must be pending; insurance can only be marked insured after verification';
  end if;
  return new;
 end if;
 if new.status is distinct from old.status and not coalesce(public.is_admin(),false) then
  raise exception 'Only KAA NAMI administrators can change provider verification status';
 end if;
 if new.insurance_status is distinct from old.insurance_status
    and new.insurance_status = 'insured'
    and not coalesce(public.is_admin(),false) then
  raise exception 'Insurance status can only be verified by KAA NAMI';
 end if;
 return new;
end;
$$;
drop trigger if exists guard_move_provider_profile_changes on public.move_providers;
create trigger guard_move_provider_profile_changes before insert or update on public.move_providers
for each row execute function public.guard_move_provider_profile_changes();
revoke all on function public.guard_move_provider_profile_changes() from public,anon,authenticated;

create or replace function public.guard_move_vehicle_status()
returns trigger language plpgsql set search_path = '' as $$
begin
 if tg_op='INSERT' and not coalesce(public.is_admin(),false) and new.status<>'pending' then
  raise exception 'New vehicles must be pending verification';
 end if;
 if tg_op='UPDATE' and new.status is distinct from old.status and not coalesce(public.is_admin(),false) then
  raise exception 'Only KAA NAMI administrators can verify vehicle documents';
 end if;
 return new;
end;
$$;
drop trigger if exists guard_move_vehicle_status on public.move_provider_vehicles;
create trigger guard_move_vehicle_status before insert or update on public.move_provider_vehicles
for each row execute function public.guard_move_vehicle_status();
revoke all on function public.guard_move_vehicle_status() from public,anon,authenticated;

create or replace function public.guard_move_verification_insert()
returns trigger language plpgsql set search_path = '' as $$
begin
 if not coalesce(public.is_admin(),false) and new.verification_status<>'pending' then
  raise exception 'Provider verification submissions must start pending';
 end if;
 return new;
end;
$$;
drop trigger if exists guard_move_verification_insert on public.move_provider_verification;
create trigger guard_move_verification_insert before insert on public.move_provider_verification
for each row execute function public.guard_move_verification_insert();
revoke all on function public.guard_move_verification_insert() from public,anon,authenticated;

create or replace function public.guard_move_payout_account()
returns trigger language plpgsql set search_path = '' as $$
begin
 if tg_op='INSERT' and not coalesce(public.is_admin(),false) and new.verification_status<>'pending' then
  raise exception 'New payout accounts must be pending verification';
 end if;
 if tg_op='UPDATE' and new.verification_status is distinct from old.verification_status and not coalesce(public.is_admin(),false) then
  raise exception 'Only KAA NAMI can verify payout accounts';
 end if;
 return new;
end;
$$;
drop trigger if exists guard_move_payout_account on public.move_payout_accounts;
create trigger guard_move_payout_account before insert or update on public.move_payout_accounts
for each row execute function public.guard_move_payout_account();
revoke all on function public.guard_move_payout_account() from public,anon,authenticated;

create or replace function public.guard_move_dispute_insert()
returns trigger language plpgsql set search_path = '' as $$
begin
 if not coalesce(public.is_admin(),false) and new.status<>'open' then
  raise exception 'New disputes must start open';
 end if;
 return new;
end;
$$;
drop trigger if exists guard_move_dispute_insert on public.move_disputes;
create trigger guard_move_dispute_insert before insert on public.move_disputes
for each row execute function public.guard_move_dispute_insert();
revoke all on function public.guard_move_dispute_insert() from public,anon,authenticated;

create or replace function public.guard_move_review_insert()
returns trigger language plpgsql set search_path = '' as $$
begin
 if not coalesce(public.is_admin(),false) and new.moderation_status<>'visible' then
  raise exception 'New reviews must use the default moderation status';
 end if;
 return new;
end;
$$;
drop trigger if exists guard_move_review_insert on public.move_reviews;
create trigger guard_move_review_insert before insert on public.move_reviews
for each row execute function public.guard_move_review_insert();
revoke all on function public.guard_move_review_insert() from public,anon,authenticated;
