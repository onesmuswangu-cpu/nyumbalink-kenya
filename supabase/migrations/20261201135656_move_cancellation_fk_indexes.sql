
create index if not exists move_cancel_comp_processed_by_idx on public.move_cancellation_compensation_records(processed_by);
create index if not exists move_cancellation_requests_requested_by_idx on public.move_cancellation_requests(requested_by);
create index if not exists move_cancellation_requests_reviewed_by_idx on public.move_cancellation_requests(reviewed_by);
create index if not exists move_refund_records_payment_record_idx on public.move_refund_records(payment_record_id);
create index if not exists move_refund_records_processed_by_idx on public.move_refund_records(processed_by);
