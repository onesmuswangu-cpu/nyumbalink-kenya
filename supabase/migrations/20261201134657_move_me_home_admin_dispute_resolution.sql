
create or replace function public.admin_resolve_move_dispute(
 p_dispute_id uuid,
 p_resolution text,
 p_notes text
)
returns boolean
language plpgsql
security invoker
set search_path = ''
as $function$
declare d public.move_disputes%rowtype; b public.move_bookings%rowtype;
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Admin access required'; end if;
 if p_resolution not in ('resolved_customer','resolved_provider','refund_required') then raise exception 'Invalid dispute resolution'; end if;
 if p_notes is null or char_length(btrim(p_notes))<10 then raise exception 'Resolution notes must be at least 10 characters'; end if;
 select * into d from public.move_disputes where id=p_dispute_id and status in ('open','under_review') for update;
 if not found then return false; end if;
 select * into b from public.move_bookings where id=d.booking_id for update;
 if not found then raise exception 'Booking not found'; end if;
 if b.payment_status<>'paid' then raise exception 'Only paid bookings can be resolved through this workflow'; end if;
 if p_resolution='resolved_provider' then
  if not exists(select 1 from public.move_evidence e where e.booking_id=b.id and e.evidence_phase='after_unloading') then
   raise exception 'After-unloading evidence is required before resolving in provider favour';
  end if;
  update public.move_bookings set booking_status='completed',payout_status='ready',updated_at=now() where id=b.id;
  update public.move_payout_records set payout_status='ready' where booking_id=b.id and payout_status='held';
 else
  update public.move_bookings set booking_status='disputed',payout_status='held',updated_at=now() where id=b.id;
  update public.move_payout_records set payout_status='held' where booking_id=b.id and payout_status<>'paid';
 end if;
 update public.move_disputes
 set status=p_resolution,resolution_notes=btrim(p_notes),resolved_by=(select auth.uid()),resolved_at=now()
 where id=d.id;
 return true;
end;
$function$;
revoke all on function public.admin_resolve_move_dispute(uuid,text,text) from public,anon;
grant execute on function public.admin_resolve_move_dispute(uuid,text,text) to authenticated;
