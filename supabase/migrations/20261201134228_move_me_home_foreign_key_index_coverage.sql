
create index if not exists move_booking_staff_assigned_by_idx on public.move_booking_staff_assignments(assigned_by);
create index if not exists move_booking_staff_provider_id_idx on public.move_booking_staff_assignments(provider_id);
create index if not exists move_review_reports_reporter_id_idx on public.move_review_reports(reporter_id);
create index if not exists move_review_reports_reviewed_by_idx on public.move_review_reports(reviewed_by);
