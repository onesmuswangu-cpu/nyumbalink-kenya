-- KAA NAMI Move Me Home provider verification hardening.
-- Apply after MOVE_ME_HOME_DEV_SCHEMA_SNAPSHOT.sql.
-- All document uploads are private in move-provider-private; owners are checked by Storage owner_id.

create or replace function public.guard_move_verification_insert()
returns trigger language plpgsql set search_path = '' as $function$
declare v_provider public.move_providers%rowtype;
begin
 select * into v_provider from public.move_providers where id=new.provider_id for key share;
 if not found or v_provider.owner_user_id is distinct from new.submitted_by then raise exception 'Provider verification must belong to the provider account owner'; end if;
 if tg_op='INSERT' and not coalesce(public.is_admin(),false) and new.verification_status<>'pending' then raise exception 'Provider verification submissions must start pending'; end if;
 if tg_op='UPDATE' and new.verification_status is distinct from old.verification_status and not coalesce(public.is_admin(),false) then raise exception 'Only KAA NAMI administrators can verify provider documents'; end if;
 if not exists(select 1 from storage.objects o where o.bucket_id='move-provider-private' and o.name=new.id_document_path and o.owner_id=new.submitted_by::text) then raise exception 'A valid private National ID document is required'; end if;
 if v_provider.provider_type='company' then
  if new.business_document_path is null or not exists(select 1 from storage.objects o where o.bucket_id='move-provider-private' and o.name=new.business_document_path and o.owner_id=new.submitted_by::text) then raise exception 'Company accounts must upload a valid company registration document'; end if;
 elsif new.business_document_path is not null and not exists(select 1 from storage.objects o where o.bucket_id='move-provider-private' and o.name=new.business_document_path and o.owner_id=new.submitted_by::text) then
  raise exception 'Business document is not available in the provider private folder';
 end if;
 if new.insurance_document_path is not null and not exists(select 1 from storage.objects o where o.bucket_id='move-provider-private' and o.name=new.insurance_document_path and o.owner_id=new.submitted_by::text) then raise exception 'Insurance document is not available in the provider private folder'; end if;
 if new.insurance_expiry is not null and new.insurance_document_path is null then raise exception 'Insurance expiry cannot be recorded without the insurance document'; end if;
 return new;
end;
$function$;
drop trigger if exists guard_move_verification_insert on public.move_provider_verification;
create trigger guard_move_verification_insert before insert or update on public.move_provider_verification for each row execute function public.guard_move_verification_insert();

create or replace function public.guard_move_provider_staff()
returns trigger language plpgsql set search_path = '' as $function$
declare v_owner uuid;
begin
 select owner_user_id into v_owner from public.move_providers where id=new.provider_id;
 if v_owner is null then raise exception 'Provider account not found'; end if;
 if tg_op='INSERT' and not coalesce(public.is_admin(),false) and new.status<>'pending' then raise exception 'New company team members must be pending verification'; end if;
 if tg_op='UPDATE' and new.status is distinct from old.status and not coalesce(public.is_admin(),false) then raise exception 'Only KAA NAMI administrators can verify team members'; end if;
 if not exists(select 1 from storage.objects o where o.bucket_id='move-provider-private' and o.name=new.id_document_path and o.owner_id=v_owner::text) then raise exception 'A valid National ID document is required for each team member'; end if;
 if new.staff_role='driver' and (new.driver_licence_path is null or not exists(select 1 from storage.objects o where o.bucket_id='move-provider-private' and o.name=new.driver_licence_path and o.owner_id=v_owner::text)) then raise exception 'Every driver must provide a valid driving licence document'; end if;
 return new;
end;
$function$;

create or replace function public.guard_move_vehicle_status()
returns trigger language plpgsql set search_path = '' as $function$
declare v_owner uuid;
begin
 select owner_user_id into v_owner from public.move_providers where id=new.provider_id;
 if v_owner is null then raise exception 'Provider account not found'; end if;
 if tg_op='INSERT' and not coalesce(public.is_admin(),false) and new.status<>'pending' then raise exception 'New vehicles must be pending verification'; end if;
 if tg_op='UPDATE' and new.status is distinct from old.status and not coalesce(public.is_admin(),false) then raise exception 'Only KAA NAMI administrators can verify vehicle documents'; end if;
 if new.logbook_document_path is null or not exists(select 1 from storage.objects o where o.bucket_id='move-provider-private' and o.name=new.logbook_document_path and o.owner_id=v_owner::text) then raise exception 'A valid vehicle logbook or authority document is required'; end if;
 if new.insurance_document_path is not null and not exists(select 1 from storage.objects o where o.bucket_id='move-provider-private' and o.name=new.insurance_document_path and o.owner_id=v_owner::text) then raise exception 'Vehicle insurance document is not available in the provider private folder'; end if;
 return new;
end;
$function$;

create or replace function public.guard_move_provider_profile_changes()
returns trigger language plpgsql set search_path = '' as $function$
declare v_verification public.move_provider_verification%rowtype;
begin
 if tg_op='INSERT' then
  if not coalesce(public.is_admin(),false) and (new.status<>'pending' or new.insurance_status='insured') then raise exception 'New provider profiles must be pending; insurance can only be marked insured after verification'; end if;
  return new;
 end if;
 if new.status is distinct from old.status and not coalesce(public.is_admin(),false) then raise exception 'Only KAA NAMI administrators can change provider verification status'; end if;
 if new.insurance_status is distinct from old.insurance_status and new.insurance_status='insured' and not coalesce(public.is_admin(),false) then raise exception 'Insurance status can only be verified by KAA NAMI'; end if;
 if new.status='verified' then
  select * into v_verification from public.move_provider_verification where provider_id=new.id and verification_status='verified';
  if not found or v_verification.id_document_path is null then raise exception 'Verify the provider National ID before activating the provider'; end if;
  if new.provider_type='company' and v_verification.business_document_path is null then raise exception 'Verify the company registration document before activating the company'; end if;
  if ('transport'=any(new.services) or 'full_service'=any(new.services)) and not exists(select 1 from public.move_provider_vehicles v where v.provider_id=new.id and v.status='verified') then raise exception 'Verify at least one vehicle before activating transport or full-service jobs'; end if;
 end if;
 if new.insurance_status='insured' then
  select * into v_verification from public.move_provider_verification where provider_id=new.id and verification_status='verified';
  if not found or v_verification.insurance_document_path is null or v_verification.insurance_expiry is null or v_verification.insurance_expiry<current_date then raise exception 'Valid goods-in-transit insurance document and expiry are required before marking a provider insured'; end if;
 end if;
 return new;
end;
$function$;

create or replace function public.guard_move_quote_insert()
returns trigger language plpgsql set search_path = '' as $function$
declare r public.move_requests%rowtype; p public.move_providers%rowtype;
begin
 select * into p from public.move_providers where id=new.provider_id;
 if not found or p.owner_user_id is distinct from (select auth.uid()) or p.status<>'verified' then raise exception 'Only your verified provider account can submit quotations'; end if;
 select * into r from public.move_requests where id=new.request_id;
 if not found or r.status not in ('open','quoted') then raise exception 'This moving request is no longer open for quotations'; end if;
 if not (r.services <@ p.services or 'full_service'=any(p.services)) then raise exception 'Your provider account is not approved for all requested services'; end if;
 if ('transport'=any(r.services) or 'full_service'=any(r.services)) and not exists(select 1 from public.move_provider_vehicles v where v.provider_id=p.id and v.status='verified') then raise exception 'A verified vehicle is required before quoting transport or full-service jobs'; end if;
 if new.total_price<=0 or new.status<>'submitted' then raise exception 'Enter a positive quotation; new quotes must start submitted'; end if;
 return new;
end;
$function$;
revoke all on function public.guard_move_quote_insert() from public,anon,authenticated;
drop trigger if exists guard_move_quote_insert on public.move_quotes;
create trigger guard_move_quote_insert before insert on public.move_quotes for each row execute function public.guard_move_quote_insert();

create or replace function public.validate_move_booking_insert()
returns trigger language plpgsql set search_path = '' as $function$
declare q public.move_quotes%rowtype; r public.move_requests%rowtype; p public.move_providers%rowtype;
begin
 if new.customer_id is distinct from (select auth.uid()) then raise exception 'Booking customer must be the signed-in customer'; end if;
 select * into q from public.move_quotes where id=new.quote_id for update;
 if not found or q.status<>'submitted' then raise exception 'Quote is no longer available'; end if;
 select * into r from public.move_requests where id=new.request_id for update;
 if not found or r.customer_id<>(select auth.uid()) or r.id<>q.request_id or r.status not in ('open','quoted') then raise exception 'This quote does not belong to an open request owned by you'; end if;
 select * into p from public.move_providers where id=q.provider_id;
 if not found or p.status<>'verified' or not (r.services <@ p.services or 'full_service'=any(p.services)) then raise exception 'Provider is not currently eligible for all requested services'; end if;
 if ('transport'=any(r.services) or 'full_service'=any(r.services)) and not exists(select 1 from public.move_provider_vehicles v where v.provider_id=p.id and v.status='verified') then raise exception 'Provider must have a verified vehicle for transport or full-service jobs'; end if;
 new.provider_id:=q.provider_id; new.total_price:=q.total_price; new.commission_rate:=20.00; new.commission_amount:=round(q.total_price*0.20,2); new.provider_amount:=q.total_price-new.commission_amount;
 return new;
end;
$function$;
