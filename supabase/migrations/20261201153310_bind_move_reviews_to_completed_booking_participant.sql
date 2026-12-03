
drop policy if exists move_reviews_completed_participant_insert on public.move_reviews;

create policy move_reviews_completed_participant_insert
on public.move_reviews
for insert
to authenticated
with check (
  reviewer_id = (select auth.uid())
  and (
    (
      reviewee_type = 'provider'
      and provider_id is not null
      and reviewee_user_id is null
      and exists (
        select 1
        from public.move_bookings b
        where b.id = move_reviews.booking_id
          and b.booking_status = 'completed'
          and b.customer_id = (select auth.uid())
          and b.provider_id = move_reviews.provider_id
      )
    )
    or
    (
      reviewee_type = 'customer'
      and provider_id is null
      and reviewee_user_id is not null
      and exists (
        select 1
        from public.move_bookings b
        join public.move_providers p on p.id = b.provider_id
        where b.id = move_reviews.booking_id
          and b.booking_status = 'completed'
          and b.customer_id = move_reviews.reviewee_user_id
          and p.owner_user_id = (select auth.uid())
      )
    )
  )
);
