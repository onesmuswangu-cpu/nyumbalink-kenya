-- The RLS policy limits DELETE to a customer's own cancelled request with no
-- booking. Grant the table privilege so authenticated users can invoke that
-- narrowly scoped policy from the failed-submission cleanup path.
grant delete on table public.move_request_private_locations to authenticated;
