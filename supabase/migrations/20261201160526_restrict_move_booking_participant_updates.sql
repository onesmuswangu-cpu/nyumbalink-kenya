REVOKE UPDATE ON TABLE public.move_bookings FROM authenticated;
GRANT UPDATE (booking_status) ON TABLE public.move_bookings TO authenticated;

COMMENT ON TABLE public.move_bookings IS
'Participant updates are restricted to booking_status. Financial, identity, payout, and confirmation fields are maintained by database triggers and trusted admin/payment workflows.';