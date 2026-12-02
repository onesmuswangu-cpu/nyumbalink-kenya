
drop policy if exists move_evidence_booking_participant_insert on public.move_evidence;

create policy move_evidence_booking_participant_insert
on public.move_evidence
for insert
to authenticated
with check (
  uploaded_by = (select auth.uid())
  and (storage.foldername(storage_path))[2] = (select auth.uid())::text
  and exists (
    select 1
    from public.move_bookings b
    where b.id = move_evidence.booking_id
      and (
        (
          b.customer_id = (select auth.uid())
          and move_evidence.evidence_phase in ('damage_or_missing_item','travel_cost_receipt')
        )
        or exists (
          select 1
          from public.move_providers p
          where p.id = b.provider_id
            and p.owner_user_id = (select auth.uid())
        )
      )
  )
);
