-- KAA NAMI Move Me Home schema snapshot
-- Apply only after the KAA NAMI baseline schema (profiles and public.is_admin()) exists.
-- Exported from the isolated development project on 2026-12-01.
-- Idempotent reference migration; replay on a clean disposable dev project before production use.

create table if not exists public.move_booking_staff_assignments (
  id uuid default gen_random_uuid() not null,
  booking_id uuid not null,
  provider_id uuid not null,
  staff_id uuid not null,
  assigned_by uuid not null,
  assignment_status text default 'assigned'::text not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_bookings (
  id uuid default gen_random_uuid() not null,
  request_id uuid not null,
  quote_id uuid not null,
  customer_id uuid not null,
  provider_id uuid not null,
  total_price numeric(12,2) not null,
  commission_rate numeric(5,2) default 20.00 not null,
  commission_amount numeric(12,2) not null,
  provider_amount numeric(12,2) not null,
  payment_status text default 'pending'::text not null,
  booking_status text default 'awaiting_payment'::text not null,
  customer_confirmed_at timestamp with time zone,
  completion_evidence_submitted_at timestamp with time zone,
  payout_status text default 'not_ready'::text not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table if not exists public.move_cancellation_compensation_records (
  id uuid default gen_random_uuid() not null,
  cancellation_request_id uuid not null,
  booking_id uuid not null,
  provider_id uuid not null,
  amount numeric(12,2) not null,
  payout_method text,
  payout_status text default 'pending'::text not null,
  payout_reference text,
  processed_by uuid,
  processed_at timestamp with time zone,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_cancellation_requests (
  id uuid default gen_random_uuid() not null,
  booking_id uuid not null,
  requested_by uuid not null,
  requester_type text not null,
  reason text not null,
  status text default 'pending'::text not null,
  travel_cost_deduction numeric(12,2) default 0 not null,
  refund_amount numeric(12,2) default 0 not null,
  resolution_notes text,
  reviewed_by uuid,
  reviewed_at timestamp with time zone,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table if not exists public.move_disputes (
  id uuid default gen_random_uuid() not null,
  booking_id uuid not null,
  opened_by uuid not null,
  dispute_category text not null,
  description text not null,
  status text default 'open'::text not null,
  resolution_notes text,
  resolved_by uuid,
  resolved_at timestamp with time zone,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_evidence (
  id uuid default gen_random_uuid() not null,
  booking_id uuid not null,
  uploaded_by uuid not null,
  evidence_phase text not null,
  storage_path text not null,
  notes text,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_messages (
  id uuid default gen_random_uuid() not null,
  booking_id uuid not null,
  sender_id uuid not null,
  message_body text not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_payment_records (
  id uuid default gen_random_uuid() not null,
  booking_id uuid not null,
  amount numeric(12,2) not null,
  currency text default 'KES'::text not null,
  payment_provider text,
  provider_reference text,
  payment_status text default 'pending'::text not null,
  verified_at timestamp with time zone,
  verified_by uuid,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_payout_accounts (
  id uuid default gen_random_uuid() not null,
  provider_id uuid not null,
  payout_method text not null,
  payee_name text not null,
  masked_account text,
  external_account_token text,
  verification_status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table if not exists public.move_payout_records (
  id uuid default gen_random_uuid() not null,
  booking_id uuid not null,
  provider_id uuid not null,
  gross_amount numeric(12,2) not null,
  commission_rate numeric(5,2) default 20.00 not null,
  commission_amount numeric(12,2) not null,
  net_amount numeric(12,2) not null,
  payout_method text,
  payout_status text default 'ready'::text not null,
  payout_reference text,
  initiated_at timestamp with time zone,
  paid_at timestamp with time zone,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_provider_members (
  id uuid default gen_random_uuid() not null,
  provider_id uuid not null,
  user_id uuid not null,
  member_role text not null,
  status text default 'invited'::text not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_provider_rating_summary (
  provider_id uuid not null,
  average_rating numeric(3,2) default 0 not null,
  review_count integer default 0 not null,
  updated_at timestamp with time zone default now() not null
);

create table if not exists public.move_provider_staff (
  id uuid default gen_random_uuid() not null,
  provider_id uuid not null,
  full_name text not null,
  phone text not null,
  staff_role text not null,
  id_document_path text not null,
  driver_licence_path text,
  status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table if not exists public.move_provider_vehicles (
  id uuid default gen_random_uuid() not null,
  provider_id uuid not null,
  vehicle_type text not null,
  make_model text,
  registration_number text not null,
  capacity_notes text,
  logbook_document_path text,
  insurance_document_path text,
  status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_provider_verification (
  provider_id uuid not null,
  submitted_by uuid not null,
  legal_name text not null,
  phone text not null,
  email text,
  id_document_path text not null,
  business_document_path text,
  insurance_document_path text,
  insurance_expiry date,
  verification_status text default 'pending'::text not null,
  admin_notes text,
  reviewed_by uuid,
  reviewed_at timestamp with time zone,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_providers (
  id uuid default gen_random_uuid() not null,
  owner_user_id uuid not null,
  provider_type text not null,
  display_name text not null,
  service_counties text[] default '{}'::text[] not null,
  service_towns text[] default '{}'::text[] not null,
  services text[] default '{}'::text[] not null,
  description text,
  team_size integer default 1 not null,
  insurance_status text default 'uninsured'::text not null,
  status text default 'pending'::text not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table if not exists public.move_quotes (
  id uuid default gen_random_uuid() not null,
  request_id uuid not null,
  provider_id uuid not null,
  total_price numeric(12,2) not null,
  currency text default 'KES'::text not null,
  breakdown jsonb default '{}'::jsonb not null,
  provider_message text,
  estimated_duration text,
  valid_until timestamp with time zone,
  status text default 'submitted'::text not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_refund_records (
  id uuid default gen_random_uuid() not null,
  cancellation_request_id uuid not null,
  booking_id uuid not null,
  payment_record_id uuid not null,
  customer_id uuid not null,
  amount numeric(12,2) not null,
  refund_status text default 'pending'::text not null,
  refund_reference text,
  processed_by uuid,
  processed_at timestamp with time zone,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_request_private_locations (
  request_id uuid not null,
  customer_id uuid not null,
  pickup_address text not null,
  pickup_landmark text,
  destination_address text not null,
  destination_landmark text,
  contact_phone text not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_requests (
  id uuid default gen_random_uuid() not null,
  customer_id uuid not null,
  pickup_county text not null,
  pickup_town text not null,
  pickup_area text,
  destination_county text not null,
  destination_town text not null,
  destination_area text,
  moving_date date not null,
  preferred_time text,
  urgency text default 'standard'::text not null,
  services text[] not null,
  belongings_description text not null,
  estimated_item_count integer,
  pickup_floor integer default 0 not null,
  destination_floor integer default 0 not null,
  pickup_has_lift boolean default false not null,
  destination_has_lift boolean default false not null,
  photo_paths text[] default '{}'::text[] not null,
  customer_notes text,
  status text default 'open'::text not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table if not exists public.move_review_reports (
  id uuid default gen_random_uuid() not null,
  review_id uuid not null,
  reporter_id uuid not null,
  reason text not null,
  details text not null,
  status text default 'open'::text not null,
  admin_notes text,
  reviewed_by uuid,
  reviewed_at timestamp with time zone,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_reviews (
  id uuid default gen_random_uuid() not null,
  booking_id uuid not null,
  reviewer_id uuid not null,
  reviewee_type text not null,
  provider_id uuid,
  reviewee_user_id uuid,
  overall_rating integer not null,
  punctuality_rating integer,
  care_rating integer,
  professionalism_rating integer,
  value_rating integer,
  communication_rating integer,
  conduct_rating integer,
  review_text text,
  moderation_status text default 'visible'::text not null,
  created_at timestamp with time zone default now() not null
);

create table if not exists public.move_tracking_events (
  id uuid default gen_random_uuid() not null,
  booking_id uuid not null,
  event_type text not null,
  event_note text,
  created_by uuid not null,
  created_at timestamp with time zone default now() not null
);

do $do$ begin if not exists (select 1 from pg_constraint where conname='move_booking_staff_assignments_assigned_by_fkey' and conrelid='public.move_booking_staff_assignments'::regclass) then alter table public.move_booking_staff_assignments add constraint move_booking_staff_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_booking_staff_assignments_assignment_status_check' and conrelid='public.move_booking_staff_assignments'::regclass) then alter table public.move_booking_staff_assignments add constraint move_booking_staff_assignments_assignment_status_check CHECK ((assignment_status = ANY (ARRAY['assigned'::text, 'completed'::text, 'removed'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_booking_staff_assignments_booking_id_fkey' and conrelid='public.move_booking_staff_assignments'::regclass) then alter table public.move_booking_staff_assignments add constraint move_booking_staff_assignments_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_booking_staff_assignments_booking_id_staff_id_key' and conrelid='public.move_booking_staff_assignments'::regclass) then alter table public.move_booking_staff_assignments add constraint move_booking_staff_assignments_booking_id_staff_id_key UNIQUE (booking_id, staff_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_booking_staff_assignments_pkey' and conrelid='public.move_booking_staff_assignments'::regclass) then alter table public.move_booking_staff_assignments add constraint move_booking_staff_assignments_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_booking_staff_assignments_provider_id_fkey' and conrelid='public.move_booking_staff_assignments'::regclass) then alter table public.move_booking_staff_assignments add constraint move_booking_staff_assignments_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_booking_staff_assignments_staff_id_fkey' and conrelid='public.move_booking_staff_assignments'::regclass) then alter table public.move_booking_staff_assignments add constraint move_booking_staff_assignments_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES move_provider_staff(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_booking_status_check' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_booking_status_check CHECK ((booking_status = ANY (ARRAY['awaiting_payment'::text, 'confirmed'::text, 'provider_en_route'::text, 'in_progress'::text, 'awaiting_customer_confirmation'::text, 'completed'::text, 'disputed'::text, 'cancelled'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_check' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_check CHECK (((commission_amount + provider_amount) = total_price)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_commission_amount_check' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_commission_amount_check CHECK ((commission_amount >= (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_commission_rate_check' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_commission_rate_check CHECK ((commission_rate = 20.00)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_customer_id_fkey' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_payment_status_check' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_payment_status_check CHECK ((payment_status = ANY (ARRAY['pending'::text, 'processing'::text, 'paid'::text, 'partially_refunded'::text, 'failed'::text, 'refunded'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_payout_status_check' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_payout_status_check CHECK ((payout_status = ANY (ARRAY['not_ready'::text, 'ready'::text, 'processing'::text, 'paid'::text, 'held'::text, 'failed'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_pkey' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_provider_amount_check' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_provider_amount_check CHECK ((provider_amount >= (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_provider_id_fkey' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_quote_id_fkey' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_quote_id_fkey FOREIGN KEY (quote_id) REFERENCES move_quotes(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_quote_id_key' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_quote_id_key UNIQUE (quote_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_request_id_fkey' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_request_id_fkey FOREIGN KEY (request_id) REFERENCES move_requests(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_request_id_key' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_request_id_key UNIQUE (request_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_bookings_total_price_check' and conrelid='public.move_bookings'::regclass) then alter table public.move_bookings add constraint move_bookings_total_price_check CHECK ((total_price > (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_compensation_rec_cancellation_request_id_fkey' and conrelid='public.move_cancellation_compensation_records'::regclass) then alter table public.move_cancellation_compensation_records add constraint move_cancellation_compensation_rec_cancellation_request_id_fkey FOREIGN KEY (cancellation_request_id) REFERENCES move_cancellation_requests(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_compensation_reco_cancellation_request_id_key' and conrelid='public.move_cancellation_compensation_records'::regclass) then alter table public.move_cancellation_compensation_records add constraint move_cancellation_compensation_reco_cancellation_request_id_key UNIQUE (cancellation_request_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_compensation_records_amount_check' and conrelid='public.move_cancellation_compensation_records'::regclass) then alter table public.move_cancellation_compensation_records add constraint move_cancellation_compensation_records_amount_check CHECK ((amount > (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_compensation_records_booking_id_fkey' and conrelid='public.move_cancellation_compensation_records'::regclass) then alter table public.move_cancellation_compensation_records add constraint move_cancellation_compensation_records_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_compensation_records_payout_method_check' and conrelid='public.move_cancellation_compensation_records'::regclass) then alter table public.move_cancellation_compensation_records add constraint move_cancellation_compensation_records_payout_method_check CHECK ((payout_method = ANY (ARRAY['mpesa'::text, 'bank_transfer'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_compensation_records_payout_status_check' and conrelid='public.move_cancellation_compensation_records'::regclass) then alter table public.move_cancellation_compensation_records add constraint move_cancellation_compensation_records_payout_status_check CHECK ((payout_status = ANY (ARRAY['pending'::text, 'processing'::text, 'paid'::text, 'failed'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_compensation_records_pkey' and conrelid='public.move_cancellation_compensation_records'::regclass) then alter table public.move_cancellation_compensation_records add constraint move_cancellation_compensation_records_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_compensation_records_processed_by_fkey' and conrelid='public.move_cancellation_compensation_records'::regclass) then alter table public.move_cancellation_compensation_records add constraint move_cancellation_compensation_records_processed_by_fkey FOREIGN KEY (processed_by) REFERENCES profiles(id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_compensation_records_provider_id_fkey' and conrelid='public.move_cancellation_compensation_records'::regclass) then alter table public.move_cancellation_compensation_records add constraint move_cancellation_compensation_records_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_requests_booking_id_fkey' and conrelid='public.move_cancellation_requests'::regclass) then alter table public.move_cancellation_requests add constraint move_cancellation_requests_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_requests_pkey' and conrelid='public.move_cancellation_requests'::regclass) then alter table public.move_cancellation_requests add constraint move_cancellation_requests_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_requests_reason_check' and conrelid='public.move_cancellation_requests'::regclass) then alter table public.move_cancellation_requests add constraint move_cancellation_requests_reason_check CHECK (((char_length(btrim(reason)) >= 10) AND (char_length(btrim(reason)) <= 2000))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_requests_refund_amount_check' and conrelid='public.move_cancellation_requests'::regclass) then alter table public.move_cancellation_requests add constraint move_cancellation_requests_refund_amount_check CHECK ((refund_amount >= (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_requests_requested_by_fkey' and conrelid='public.move_cancellation_requests'::regclass) then alter table public.move_cancellation_requests add constraint move_cancellation_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_requests_requester_type_check' and conrelid='public.move_cancellation_requests'::regclass) then alter table public.move_cancellation_requests add constraint move_cancellation_requests_requester_type_check CHECK ((requester_type = ANY (ARRAY['customer'::text, 'provider'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_requests_reviewed_by_fkey' and conrelid='public.move_cancellation_requests'::regclass) then alter table public.move_cancellation_requests add constraint move_cancellation_requests_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES profiles(id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_requests_status_check' and conrelid='public.move_cancellation_requests'::regclass) then alter table public.move_cancellation_requests add constraint move_cancellation_requests_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_cancellation_requests_travel_cost_deduction_check' and conrelid='public.move_cancellation_requests'::regclass) then alter table public.move_cancellation_requests add constraint move_cancellation_requests_travel_cost_deduction_check CHECK ((travel_cost_deduction >= (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_disputes_booking_id_fkey' and conrelid='public.move_disputes'::regclass) then alter table public.move_disputes add constraint move_disputes_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_disputes_description_check' and conrelid='public.move_disputes'::regclass) then alter table public.move_disputes add constraint move_disputes_description_check CHECK (((char_length(btrim(description)) >= 10) AND (char_length(btrim(description)) <= 4000))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_disputes_dispute_category_check' and conrelid='public.move_disputes'::regclass) then alter table public.move_disputes add constraint move_disputes_dispute_category_check CHECK ((dispute_category = ANY (ARRAY['damage'::text, 'missing_items'::text, 'provider_no_show'::text, 'incomplete_job'::text, 'payment'::text, 'other'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_disputes_opened_by_fkey' and conrelid='public.move_disputes'::regclass) then alter table public.move_disputes add constraint move_disputes_opened_by_fkey FOREIGN KEY (opened_by) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_disputes_pkey' and conrelid='public.move_disputes'::regclass) then alter table public.move_disputes add constraint move_disputes_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_disputes_resolved_by_fkey' and conrelid='public.move_disputes'::regclass) then alter table public.move_disputes add constraint move_disputes_resolved_by_fkey FOREIGN KEY (resolved_by) REFERENCES profiles(id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_disputes_status_check' and conrelid='public.move_disputes'::regclass) then alter table public.move_disputes add constraint move_disputes_status_check CHECK ((status = ANY (ARRAY['open'::text, 'under_review'::text, 'resolved_customer'::text, 'resolved_provider'::text, 'refund_required'::text, 'closed'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_evidence_booking_id_fkey' and conrelid='public.move_evidence'::regclass) then alter table public.move_evidence add constraint move_evidence_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_evidence_evidence_phase_check' and conrelid='public.move_evidence'::regclass) then alter table public.move_evidence add constraint move_evidence_evidence_phase_check CHECK ((evidence_phase = ANY (ARRAY['before_loading'::text, 'after_unloading'::text, 'damage_or_missing_item'::text, 'travel_cost_receipt'::text, 'other'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_evidence_pkey' and conrelid='public.move_evidence'::regclass) then alter table public.move_evidence add constraint move_evidence_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_evidence_uploaded_by_fkey' and conrelid='public.move_evidence'::regclass) then alter table public.move_evidence add constraint move_evidence_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_messages_booking_id_fkey' and conrelid='public.move_messages'::regclass) then alter table public.move_messages add constraint move_messages_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_messages_message_body_check' and conrelid='public.move_messages'::regclass) then alter table public.move_messages add constraint move_messages_message_body_check CHECK (((char_length(btrim(message_body)) >= 1) AND (char_length(btrim(message_body)) <= 4000))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_messages_pkey' and conrelid='public.move_messages'::regclass) then alter table public.move_messages add constraint move_messages_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_messages_sender_id_fkey' and conrelid='public.move_messages'::regclass) then alter table public.move_messages add constraint move_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payment_records_amount_check' and conrelid='public.move_payment_records'::regclass) then alter table public.move_payment_records add constraint move_payment_records_amount_check CHECK ((amount > (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payment_records_booking_id_fkey' and conrelid='public.move_payment_records'::regclass) then alter table public.move_payment_records add constraint move_payment_records_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payment_records_booking_id_key' and conrelid='public.move_payment_records'::regclass) then alter table public.move_payment_records add constraint move_payment_records_booking_id_key UNIQUE (booking_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payment_records_currency_check' and conrelid='public.move_payment_records'::regclass) then alter table public.move_payment_records add constraint move_payment_records_currency_check CHECK ((currency = 'KES'::text)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payment_records_payment_status_check' and conrelid='public.move_payment_records'::regclass) then alter table public.move_payment_records add constraint move_payment_records_payment_status_check CHECK ((payment_status = ANY (ARRAY['pending'::text, 'processing'::text, 'paid'::text, 'partially_refunded'::text, 'failed'::text, 'refunded'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payment_records_pkey' and conrelid='public.move_payment_records'::regclass) then alter table public.move_payment_records add constraint move_payment_records_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payment_records_provider_reference_key' and conrelid='public.move_payment_records'::regclass) then alter table public.move_payment_records add constraint move_payment_records_provider_reference_key UNIQUE (provider_reference); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payment_records_verified_by_fkey' and conrelid='public.move_payment_records'::regclass) then alter table public.move_payment_records add constraint move_payment_records_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES profiles(id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_accounts_masked_account_check' and conrelid='public.move_payout_accounts'::regclass) then alter table public.move_payout_accounts add constraint move_payout_accounts_masked_account_check CHECK (((masked_account IS NULL) OR (char_length(masked_account) <= 40))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_accounts_payout_method_check' and conrelid='public.move_payout_accounts'::regclass) then alter table public.move_payout_accounts add constraint move_payout_accounts_payout_method_check CHECK ((payout_method = ANY (ARRAY['mpesa'::text, 'bank_transfer'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_accounts_pkey' and conrelid='public.move_payout_accounts'::regclass) then alter table public.move_payout_accounts add constraint move_payout_accounts_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_accounts_provider_id_fkey' and conrelid='public.move_payout_accounts'::regclass) then alter table public.move_payout_accounts add constraint move_payout_accounts_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_accounts_verification_status_check' and conrelid='public.move_payout_accounts'::regclass) then alter table public.move_payout_accounts add constraint move_payout_accounts_verification_status_check CHECK ((verification_status = ANY (ARRAY['pending'::text, 'verified'::text, 'rejected'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_booking_id_fkey' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_booking_id_key' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_booking_id_key UNIQUE (booking_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_check' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_check CHECK (((commission_amount + net_amount) = gross_amount)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_commission_amount_check' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_commission_amount_check CHECK ((commission_amount >= (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_commission_rate_check' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_commission_rate_check CHECK ((commission_rate = 20.00)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_gross_amount_check' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_gross_amount_check CHECK ((gross_amount > (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_net_amount_check' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_net_amount_check CHECK ((net_amount >= (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_payout_method_check' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_payout_method_check CHECK ((payout_method = ANY (ARRAY['mpesa'::text, 'bank_transfer'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_payout_status_check' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_payout_status_check CHECK ((payout_status = ANY (ARRAY['ready'::text, 'processing'::text, 'paid'::text, 'held'::text, 'failed'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_pkey' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_payout_records_provider_id_fkey' and conrelid='public.move_payout_records'::regclass) then alter table public.move_payout_records add constraint move_payout_records_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_members_member_role_check' and conrelid='public.move_provider_members'::regclass) then alter table public.move_provider_members add constraint move_provider_members_member_role_check CHECK ((member_role = ANY (ARRAY['manager'::text, 'driver'::text, 'worker'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_members_pkey' and conrelid='public.move_provider_members'::regclass) then alter table public.move_provider_members add constraint move_provider_members_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_members_provider_id_fkey' and conrelid='public.move_provider_members'::regclass) then alter table public.move_provider_members add constraint move_provider_members_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_members_provider_id_user_id_key' and conrelid='public.move_provider_members'::regclass) then alter table public.move_provider_members add constraint move_provider_members_provider_id_user_id_key UNIQUE (provider_id, user_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_members_status_check' and conrelid='public.move_provider_members'::regclass) then alter table public.move_provider_members add constraint move_provider_members_status_check CHECK ((status = ANY (ARRAY['invited'::text, 'active'::text, 'suspended'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_members_user_id_fkey' and conrelid='public.move_provider_members'::regclass) then alter table public.move_provider_members add constraint move_provider_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_rating_summary_average_rating_check' and conrelid='public.move_provider_rating_summary'::regclass) then alter table public.move_provider_rating_summary add constraint move_provider_rating_summary_average_rating_check CHECK (((average_rating >= (0)::numeric) AND (average_rating <= (5)::numeric))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_rating_summary_pkey' and conrelid='public.move_provider_rating_summary'::regclass) then alter table public.move_provider_rating_summary add constraint move_provider_rating_summary_pkey PRIMARY KEY (provider_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_rating_summary_provider_id_fkey' and conrelid='public.move_provider_rating_summary'::regclass) then alter table public.move_provider_rating_summary add constraint move_provider_rating_summary_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_rating_summary_review_count_check' and conrelid='public.move_provider_rating_summary'::regclass) then alter table public.move_provider_rating_summary add constraint move_provider_rating_summary_review_count_check CHECK ((review_count >= 0)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_staff_full_name_check' and conrelid='public.move_provider_staff'::regclass) then alter table public.move_provider_staff add constraint move_provider_staff_full_name_check CHECK (((char_length(btrim(full_name)) >= 2) AND (char_length(btrim(full_name)) <= 160))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_staff_phone_check' and conrelid='public.move_provider_staff'::regclass) then alter table public.move_provider_staff add constraint move_provider_staff_phone_check CHECK (((char_length(btrim(phone)) >= 7) AND (char_length(btrim(phone)) <= 30))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_staff_pkey' and conrelid='public.move_provider_staff'::regclass) then alter table public.move_provider_staff add constraint move_provider_staff_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_staff_provider_id_fkey' and conrelid='public.move_provider_staff'::regclass) then alter table public.move_provider_staff add constraint move_provider_staff_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_staff_staff_role_check' and conrelid='public.move_provider_staff'::regclass) then alter table public.move_provider_staff add constraint move_provider_staff_staff_role_check CHECK ((staff_role = ANY (ARRAY['manager'::text, 'driver'::text, 'loader'::text, 'packer'::text, 'helper'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_staff_status_check' and conrelid='public.move_provider_staff'::regclass) then alter table public.move_provider_staff add constraint move_provider_staff_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'verified'::text, 'rejected'::text, 'suspended'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_vehicles_pkey' and conrelid='public.move_provider_vehicles'::regclass) then alter table public.move_provider_vehicles add constraint move_provider_vehicles_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_vehicles_provider_id_fkey' and conrelid='public.move_provider_vehicles'::regclass) then alter table public.move_provider_vehicles add constraint move_provider_vehicles_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_vehicles_status_check' and conrelid='public.move_provider_vehicles'::regclass) then alter table public.move_provider_vehicles add constraint move_provider_vehicles_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'verified'::text, 'rejected'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_vehicles_vehicle_type_check' and conrelid='public.move_provider_vehicles'::regclass) then alter table public.move_provider_vehicles add constraint move_provider_vehicles_vehicle_type_check CHECK ((vehicle_type = ANY (ARRAY['pickup'::text, 'van'::text, 'lorry'::text, 'other'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_verification_legal_name_check' and conrelid='public.move_provider_verification'::regclass) then alter table public.move_provider_verification add constraint move_provider_verification_legal_name_check CHECK (((char_length(btrim(legal_name)) >= 2) AND (char_length(btrim(legal_name)) <= 160))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_verification_phone_check' and conrelid='public.move_provider_verification'::regclass) then alter table public.move_provider_verification add constraint move_provider_verification_phone_check CHECK (((char_length(btrim(phone)) >= 7) AND (char_length(btrim(phone)) <= 30))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_verification_pkey' and conrelid='public.move_provider_verification'::regclass) then alter table public.move_provider_verification add constraint move_provider_verification_pkey PRIMARY KEY (provider_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_verification_provider_id_fkey' and conrelid='public.move_provider_verification'::regclass) then alter table public.move_provider_verification add constraint move_provider_verification_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_verification_reviewed_by_fkey' and conrelid='public.move_provider_verification'::regclass) then alter table public.move_provider_verification add constraint move_provider_verification_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES profiles(id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_verification_submitted_by_fkey' and conrelid='public.move_provider_verification'::regclass) then alter table public.move_provider_verification add constraint move_provider_verification_submitted_by_fkey FOREIGN KEY (submitted_by) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_provider_verification_verification_status_check' and conrelid='public.move_provider_verification'::regclass) then alter table public.move_provider_verification add constraint move_provider_verification_verification_status_check CHECK ((verification_status = ANY (ARRAY['pending'::text, 'verified'::text, 'rejected'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_providers_display_name_check' and conrelid='public.move_providers'::regclass) then alter table public.move_providers add constraint move_providers_display_name_check CHECK (((char_length(btrim(display_name)) >= 2) AND (char_length(btrim(display_name)) <= 120))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_providers_insurance_status_check' and conrelid='public.move_providers'::regclass) then alter table public.move_providers add constraint move_providers_insurance_status_check CHECK ((insurance_status = ANY (ARRAY['insured'::text, 'uninsured'::text, 'pending_verification'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_providers_owner_user_id_fkey' and conrelid='public.move_providers'::regclass) then alter table public.move_providers add constraint move_providers_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_providers_owner_user_id_key' and conrelid='public.move_providers'::regclass) then alter table public.move_providers add constraint move_providers_owner_user_id_key UNIQUE (owner_user_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_providers_pkey' and conrelid='public.move_providers'::regclass) then alter table public.move_providers add constraint move_providers_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_providers_provider_type_check' and conrelid='public.move_providers'::regclass) then alter table public.move_providers add constraint move_providers_provider_type_check CHECK ((provider_type = ANY (ARRAY['individual'::text, 'company'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_providers_status_check' and conrelid='public.move_providers'::regclass) then alter table public.move_providers add constraint move_providers_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'verified'::text, 'rejected'::text, 'suspended'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_providers_team_size_check' and conrelid='public.move_providers'::regclass) then alter table public.move_providers add constraint move_providers_team_size_check CHECK (((team_size >= 1) AND (team_size <= 500))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_quotes_currency_check' and conrelid='public.move_quotes'::regclass) then alter table public.move_quotes add constraint move_quotes_currency_check CHECK ((currency = 'KES'::text)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_quotes_pkey' and conrelid='public.move_quotes'::regclass) then alter table public.move_quotes add constraint move_quotes_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_quotes_provider_id_fkey' and conrelid='public.move_quotes'::regclass) then alter table public.move_quotes add constraint move_quotes_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_quotes_request_id_fkey' and conrelid='public.move_quotes'::regclass) then alter table public.move_quotes add constraint move_quotes_request_id_fkey FOREIGN KEY (request_id) REFERENCES move_requests(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_quotes_request_id_provider_id_key' and conrelid='public.move_quotes'::regclass) then alter table public.move_quotes add constraint move_quotes_request_id_provider_id_key UNIQUE (request_id, provider_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_quotes_status_check' and conrelid='public.move_quotes'::regclass) then alter table public.move_quotes add constraint move_quotes_status_check CHECK ((status = ANY (ARRAY['submitted'::text, 'accepted'::text, 'declined'::text, 'withdrawn'::text, 'expired'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_quotes_total_price_check' and conrelid='public.move_quotes'::regclass) then alter table public.move_quotes add constraint move_quotes_total_price_check CHECK ((total_price > (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_refund_records_amount_check' and conrelid='public.move_refund_records'::regclass) then alter table public.move_refund_records add constraint move_refund_records_amount_check CHECK ((amount > (0)::numeric)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_refund_records_booking_id_fkey' and conrelid='public.move_refund_records'::regclass) then alter table public.move_refund_records add constraint move_refund_records_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_refund_records_cancellation_request_id_fkey' and conrelid='public.move_refund_records'::regclass) then alter table public.move_refund_records add constraint move_refund_records_cancellation_request_id_fkey FOREIGN KEY (cancellation_request_id) REFERENCES move_cancellation_requests(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_refund_records_cancellation_request_id_key' and conrelid='public.move_refund_records'::regclass) then alter table public.move_refund_records add constraint move_refund_records_cancellation_request_id_key UNIQUE (cancellation_request_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_refund_records_customer_id_fkey' and conrelid='public.move_refund_records'::regclass) then alter table public.move_refund_records add constraint move_refund_records_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_refund_records_payment_record_id_fkey' and conrelid='public.move_refund_records'::regclass) then alter table public.move_refund_records add constraint move_refund_records_payment_record_id_fkey FOREIGN KEY (payment_record_id) REFERENCES move_payment_records(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_refund_records_pkey' and conrelid='public.move_refund_records'::regclass) then alter table public.move_refund_records add constraint move_refund_records_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_refund_records_processed_by_fkey' and conrelid='public.move_refund_records'::regclass) then alter table public.move_refund_records add constraint move_refund_records_processed_by_fkey FOREIGN KEY (processed_by) REFERENCES profiles(id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_refund_records_refund_status_check' and conrelid='public.move_refund_records'::regclass) then alter table public.move_refund_records add constraint move_refund_records_refund_status_check CHECK ((refund_status = ANY (ARRAY['pending'::text, 'processing'::text, 'paid'::text, 'failed'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_request_private_locations_customer_id_fkey' and conrelid='public.move_request_private_locations'::regclass) then alter table public.move_request_private_locations add constraint move_request_private_locations_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_request_private_locations_pkey' and conrelid='public.move_request_private_locations'::regclass) then alter table public.move_request_private_locations add constraint move_request_private_locations_pkey PRIMARY KEY (request_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_request_private_locations_request_id_fkey' and conrelid='public.move_request_private_locations'::regclass) then alter table public.move_request_private_locations add constraint move_request_private_locations_request_id_fkey FOREIGN KEY (request_id) REFERENCES move_requests(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_requests_customer_id_fkey' and conrelid='public.move_requests'::regclass) then alter table public.move_requests add constraint move_requests_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_requests_destination_floor_check' and conrelid='public.move_requests'::regclass) then alter table public.move_requests add constraint move_requests_destination_floor_check CHECK (((destination_floor >= 0) AND (destination_floor <= 100))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_requests_estimated_item_count_check' and conrelid='public.move_requests'::regclass) then alter table public.move_requests add constraint move_requests_estimated_item_count_check CHECK (((estimated_item_count IS NULL) OR ((estimated_item_count >= 1) AND (estimated_item_count <= 10000)))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_requests_pickup_floor_check' and conrelid='public.move_requests'::regclass) then alter table public.move_requests add constraint move_requests_pickup_floor_check CHECK (((pickup_floor >= 0) AND (pickup_floor <= 100))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_requests_pkey' and conrelid='public.move_requests'::regclass) then alter table public.move_requests add constraint move_requests_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_requests_services_check' and conrelid='public.move_requests'::regclass) then alter table public.move_requests add constraint move_requests_services_check CHECK ((cardinality(services) > 0)); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_requests_status_check' and conrelid='public.move_requests'::regclass) then alter table public.move_requests add constraint move_requests_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'open'::text, 'quoted'::text, 'assigned'::text, 'in_progress'::text, 'awaiting_customer_confirmation'::text, 'completed'::text, 'disputed'::text, 'cancelled'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_requests_urgency_check' and conrelid='public.move_requests'::regclass) then alter table public.move_requests add constraint move_requests_urgency_check CHECK ((urgency = ANY (ARRAY['standard'::text, 'urgent'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_review_reports_details_check' and conrelid='public.move_review_reports'::regclass) then alter table public.move_review_reports add constraint move_review_reports_details_check CHECK (((char_length(btrim(details)) >= 10) AND (char_length(btrim(details)) <= 2000))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_review_reports_pkey' and conrelid='public.move_review_reports'::regclass) then alter table public.move_review_reports add constraint move_review_reports_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_review_reports_reason_check' and conrelid='public.move_review_reports'::regclass) then alter table public.move_review_reports add constraint move_review_reports_reason_check CHECK ((reason = ANY (ARRAY['false_information'::text, 'abusive'::text, 'conflict_of_interest'::text, 'irrelevant'::text, 'other'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_review_reports_reporter_id_fkey' and conrelid='public.move_review_reports'::regclass) then alter table public.move_review_reports add constraint move_review_reports_reporter_id_fkey FOREIGN KEY (reporter_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_review_reports_review_id_fkey' and conrelid='public.move_review_reports'::regclass) then alter table public.move_review_reports add constraint move_review_reports_review_id_fkey FOREIGN KEY (review_id) REFERENCES move_reviews(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_review_reports_review_id_reporter_id_key' and conrelid='public.move_review_reports'::regclass) then alter table public.move_review_reports add constraint move_review_reports_review_id_reporter_id_key UNIQUE (review_id, reporter_id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_review_reports_reviewed_by_fkey' and conrelid='public.move_review_reports'::regclass) then alter table public.move_review_reports add constraint move_review_reports_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES profiles(id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_review_reports_status_check' and conrelid='public.move_review_reports'::regclass) then alter table public.move_review_reports add constraint move_review_reports_status_check CHECK ((status = ANY (ARRAY['open'::text, 'under_review'::text, 'resolved'::text, 'rejected'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_booking_id_fkey' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_booking_id_reviewer_id_reviewee_type_key' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_booking_id_reviewer_id_reviewee_type_key UNIQUE (booking_id, reviewer_id, reviewee_type); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_care_rating_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_care_rating_check CHECK (((care_rating >= 1) AND (care_rating <= 5))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_check CHECK ((((reviewee_type = 'provider'::text) AND (provider_id IS NOT NULL) AND (reviewee_user_id IS NULL)) OR ((reviewee_type = 'customer'::text) AND (reviewee_user_id IS NOT NULL) AND (provider_id IS NULL)))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_communication_rating_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_communication_rating_check CHECK (((communication_rating >= 1) AND (communication_rating <= 5))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_conduct_rating_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_conduct_rating_check CHECK (((conduct_rating >= 1) AND (conduct_rating <= 5))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_moderation_status_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_moderation_status_check CHECK ((moderation_status = ANY (ARRAY['visible'::text, 'reported'::text, 'under_review'::text, 'hidden'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_overall_rating_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_overall_rating_check CHECK (((overall_rating >= 1) AND (overall_rating <= 5))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_pkey' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_pkey PRIMARY KEY (id); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_professionalism_rating_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_professionalism_rating_check CHECK (((professionalism_rating >= 1) AND (professionalism_rating <= 5))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_provider_id_fkey' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES move_providers(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_punctuality_rating_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_punctuality_rating_check CHECK (((punctuality_rating >= 1) AND (punctuality_rating <= 5))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_reviewee_type_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_reviewee_type_check CHECK ((reviewee_type = ANY (ARRAY['provider'::text, 'customer'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_reviewee_user_id_fkey' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_reviewee_user_id_fkey FOREIGN KEY (reviewee_user_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_reviewer_id_fkey' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_reviews_value_rating_check' and conrelid='public.move_reviews'::regclass) then alter table public.move_reviews add constraint move_reviews_value_rating_check CHECK (((value_rating >= 1) AND (value_rating <= 5))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_tracking_events_booking_id_fkey' and conrelid='public.move_tracking_events'::regclass) then alter table public.move_tracking_events add constraint move_tracking_events_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES move_bookings(id) ON DELETE CASCADE; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_tracking_events_created_by_fkey' and conrelid='public.move_tracking_events'::regclass) then alter table public.move_tracking_events add constraint move_tracking_events_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE RESTRICT; end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_tracking_events_event_type_check' and conrelid='public.move_tracking_events'::regclass) then alter table public.move_tracking_events add constraint move_tracking_events_event_type_check CHECK ((event_type = ANY (ARRAY['booking_received'::text, 'provider_selected'::text, 'payment_confirmed'::text, 'provider_on_the_way'::text, 'moving_in_progress'::text, 'move_completed'::text, 'provider_payout_released'::text, 'problem_reported'::text]))); end if; end $do$;
do $do$ begin if not exists (select 1 from pg_constraint where conname='move_tracking_events_pkey' and conrelid='public.move_tracking_events'::regclass) then alter table public.move_tracking_events add constraint move_tracking_events_pkey PRIMARY KEY (id); end if; end $do$;

CREATE INDEX IF NOT EXISTS move_booking_staff_assigned_by_idx ON public.move_booking_staff_assignments USING btree (assigned_by);
CREATE UNIQUE INDEX IF NOT EXISTS move_booking_staff_assignments_booking_id_staff_id_key ON public.move_booking_staff_assignments USING btree (booking_id, staff_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_booking_staff_assignments_pkey ON public.move_booking_staff_assignments USING btree (id);
CREATE INDEX IF NOT EXISTS move_booking_staff_booking_idx ON public.move_booking_staff_assignments USING btree (booking_id);
CREATE INDEX IF NOT EXISTS move_booking_staff_provider_id_idx ON public.move_booking_staff_assignments USING btree (provider_id);
CREATE INDEX IF NOT EXISTS move_booking_staff_staff_idx ON public.move_booking_staff_assignments USING btree (staff_id);
CREATE INDEX IF NOT EXISTS move_bookings_customer_id_idx ON public.move_bookings USING btree (customer_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_bookings_pkey ON public.move_bookings USING btree (id);
CREATE INDEX IF NOT EXISTS move_bookings_provider_id_idx ON public.move_bookings USING btree (provider_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_bookings_quote_id_key ON public.move_bookings USING btree (quote_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_bookings_request_id_key ON public.move_bookings USING btree (request_id);
CREATE INDEX IF NOT EXISTS move_cancel_comp_booking_idx ON public.move_cancellation_compensation_records USING btree (booking_id);
CREATE INDEX IF NOT EXISTS move_cancel_comp_provider_idx ON public.move_cancellation_compensation_records USING btree (provider_id, payout_status);
CREATE UNIQUE INDEX IF NOT EXISTS move_cancellation_compensation_reco_cancellation_request_id_key ON public.move_cancellation_compensation_records USING btree (cancellation_request_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_cancellation_compensation_records_pkey ON public.move_cancellation_compensation_records USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS move_cancellation_one_pending_per_booking_idx ON public.move_cancellation_requests USING btree (booking_id) WHERE (status = 'pending'::text);
CREATE INDEX IF NOT EXISTS move_cancellation_requests_booking_idx ON public.move_cancellation_requests USING btree (booking_id, status);
CREATE UNIQUE INDEX IF NOT EXISTS move_cancellation_requests_pkey ON public.move_cancellation_requests USING btree (id);
CREATE INDEX IF NOT EXISTS move_disputes_booking_id_idx ON public.move_disputes USING btree (booking_id);
CREATE INDEX IF NOT EXISTS move_disputes_opened_by_idx ON public.move_disputes USING btree (opened_by);
CREATE UNIQUE INDEX IF NOT EXISTS move_disputes_pkey ON public.move_disputes USING btree (id);
CREATE INDEX IF NOT EXISTS move_disputes_resolved_by_idx ON public.move_disputes USING btree (resolved_by);
CREATE INDEX IF NOT EXISTS move_evidence_booking_id_idx ON public.move_evidence USING btree (booking_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_evidence_pkey ON public.move_evidence USING btree (id);
CREATE INDEX IF NOT EXISTS move_evidence_uploaded_by_idx ON public.move_evidence USING btree (uploaded_by);
CREATE INDEX IF NOT EXISTS move_messages_booking_id_idx ON public.move_messages USING btree (booking_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_messages_pkey ON public.move_messages USING btree (id);
CREATE INDEX IF NOT EXISTS move_messages_sender_id_idx ON public.move_messages USING btree (sender_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_payment_records_booking_id_key ON public.move_payment_records USING btree (booking_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_payment_records_pkey ON public.move_payment_records USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS move_payment_records_provider_reference_key ON public.move_payment_records USING btree (provider_reference);
CREATE INDEX IF NOT EXISTS move_payment_records_verified_by_idx ON public.move_payment_records USING btree (verified_by);
CREATE UNIQUE INDEX IF NOT EXISTS move_payout_accounts_pkey ON public.move_payout_accounts USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS move_payout_accounts_provider_method_key ON public.move_payout_accounts USING btree (provider_id, payout_method);
CREATE UNIQUE INDEX IF NOT EXISTS move_payout_records_booking_id_key ON public.move_payout_records USING btree (booking_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_payout_records_pkey ON public.move_payout_records USING btree (id);
CREATE INDEX IF NOT EXISTS move_payout_records_provider_id_idx ON public.move_payout_records USING btree (provider_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_provider_members_pkey ON public.move_provider_members USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS move_provider_members_provider_id_user_id_key ON public.move_provider_members USING btree (provider_id, user_id);
CREATE INDEX IF NOT EXISTS move_provider_members_user_id_idx ON public.move_provider_members USING btree (user_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_provider_rating_summary_pkey ON public.move_provider_rating_summary USING btree (provider_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_provider_staff_pkey ON public.move_provider_staff USING btree (id);
CREATE INDEX IF NOT EXISTS move_provider_staff_provider_idx ON public.move_provider_staff USING btree (provider_id, status);
CREATE UNIQUE INDEX IF NOT EXISTS move_provider_vehicles_pkey ON public.move_provider_vehicles USING btree (id);
CREATE INDEX IF NOT EXISTS move_provider_vehicles_provider_id_idx ON public.move_provider_vehicles USING btree (provider_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_provider_verification_pkey ON public.move_provider_verification USING btree (provider_id);
CREATE INDEX IF NOT EXISTS move_provider_verification_reviewed_by_idx ON public.move_provider_verification USING btree (reviewed_by);
CREATE INDEX IF NOT EXISTS move_provider_verification_submitted_by_idx ON public.move_provider_verification USING btree (submitted_by);
CREATE UNIQUE INDEX IF NOT EXISTS move_providers_owner_user_id_key ON public.move_providers USING btree (owner_user_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_providers_pkey ON public.move_providers USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS move_quotes_pkey ON public.move_quotes USING btree (id);
CREATE INDEX IF NOT EXISTS move_quotes_provider_id_idx ON public.move_quotes USING btree (provider_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_quotes_request_id_provider_id_key ON public.move_quotes USING btree (request_id, provider_id);
CREATE INDEX IF NOT EXISTS move_refund_records_booking_idx ON public.move_refund_records USING btree (booking_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_refund_records_cancellation_request_id_key ON public.move_refund_records USING btree (cancellation_request_id);
CREATE INDEX IF NOT EXISTS move_refund_records_customer_idx ON public.move_refund_records USING btree (customer_id, refund_status);
CREATE UNIQUE INDEX IF NOT EXISTS move_refund_records_pkey ON public.move_refund_records USING btree (id);
CREATE INDEX IF NOT EXISTS move_request_private_locations_customer_id_idx ON public.move_request_private_locations USING btree (customer_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_request_private_locations_pkey ON public.move_request_private_locations USING btree (request_id);
CREATE INDEX IF NOT EXISTS move_requests_customer_id_idx ON public.move_requests USING btree (customer_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_requests_pkey ON public.move_requests USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS move_review_reports_pkey ON public.move_review_reports USING btree (id);
CREATE INDEX IF NOT EXISTS move_review_reports_reporter_id_idx ON public.move_review_reports USING btree (reporter_id);
CREATE UNIQUE INDEX IF NOT EXISTS move_review_reports_review_id_reporter_id_key ON public.move_review_reports USING btree (review_id, reporter_id);
CREATE INDEX IF NOT EXISTS move_review_reports_review_idx ON public.move_review_reports USING btree (review_id, status);
CREATE INDEX IF NOT EXISTS move_review_reports_reviewed_by_idx ON public.move_review_reports USING btree (reviewed_by);
CREATE UNIQUE INDEX IF NOT EXISTS move_reviews_booking_id_reviewer_id_reviewee_type_key ON public.move_reviews USING btree (booking_id, reviewer_id, reviewee_type);
CREATE UNIQUE INDEX IF NOT EXISTS move_reviews_pkey ON public.move_reviews USING btree (id);
CREATE INDEX IF NOT EXISTS move_reviews_provider_id_idx ON public.move_reviews USING btree (provider_id);
CREATE INDEX IF NOT EXISTS move_reviews_reviewee_user_id_idx ON public.move_reviews USING btree (reviewee_user_id);
CREATE INDEX IF NOT EXISTS move_reviews_reviewer_id_idx ON public.move_reviews USING btree (reviewer_id);
CREATE INDEX IF NOT EXISTS move_tracking_events_booking_id_idx ON public.move_tracking_events USING btree (booking_id);
CREATE INDEX IF NOT EXISTS move_tracking_events_created_by_idx ON public.move_tracking_events USING btree (created_by);
CREATE UNIQUE INDEX IF NOT EXISTS move_tracking_events_pkey ON public.move_tracking_events USING btree (id);

CREATE OR REPLACE FUNCTION public.admin_mark_move_cancellation_compensation_paid(p_compensation_id uuid, p_method text, p_reference text)
 RETURNS boolean
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Admin access required'; end if;
 if p_method not in ('mpesa','bank_transfer') then raise exception 'Invalid payout method'; end if;
 if p_reference is null or char_length(btrim(p_reference))<5 then raise exception 'Enter the actual compensation payout reference'; end if;
 update public.move_cancellation_compensation_records
 set payout_status='paid',payout_method=p_method,payout_reference=btrim(p_reference),processed_by=(select auth.uid()),processed_at=now()
 where id=p_compensation_id and payout_status in ('pending','processing');
 return found;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.admin_mark_move_refund_paid(p_refund_id uuid, p_reference text)
 RETURNS boolean
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare r public.move_refund_records%rowtype; v_total numeric; v_refunded numeric; v_status text;
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Admin access required'; end if;
 if p_reference is null or char_length(btrim(p_reference))<5 then raise exception 'Enter the actual refund transaction reference'; end if;
 select * into r from public.move_refund_records where id=p_refund_id and refund_status in ('pending','processing') for update;
 if not found then return false; end if;
 update public.move_refund_records set refund_status='paid',refund_reference=btrim(p_reference),processed_by=(select auth.uid()),processed_at=now() where id=r.id;
 select total_price into v_total from public.move_bookings where id=r.booking_id;
 select coalesce(sum(amount),0) into v_refunded from public.move_refund_records where booking_id=r.booking_id and refund_status='paid';
 v_status:=case when v_refunded>=v_total then 'refunded' else 'partially_refunded' end;
 update public.move_payment_records set payment_status=v_status where booking_id=r.booking_id and payment_status in ('paid','partially_refunded');
 update public.move_bookings set payment_status=v_status,payout_status='held',updated_at=now() where id=r.booking_id;
 return true;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.admin_resolve_move_cancellation(p_request_id uuid, p_decision text, p_travel_cost_deduction numeric, p_notes text)
 RETURNS boolean
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare c public.move_cancellation_requests%rowtype; b public.move_bookings%rowtype; v_refund numeric; v_payment_id uuid;
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Admin access required'; end if;
 if p_decision not in ('approve','reject') then raise exception 'Invalid cancellation decision'; end if;
 if p_notes is null or char_length(btrim(p_notes))<10 then raise exception 'Resolution notes must be at least 10 characters'; end if;
 select * into c from public.move_cancellation_requests where id=p_request_id and status='pending' for update;
 if not found then return false; end if;
 select * into b from public.move_bookings where id=c.booking_id for update;
 if not found then raise exception 'Booking not found'; end if;
 if p_decision='reject' then
  update public.move_cancellation_requests set status='rejected',resolution_notes=btrim(p_notes),reviewed_by=(select auth.uid()),reviewed_at=now(),updated_at=now() where id=c.id;
  return true;
 end if;
 if coalesce(p_travel_cost_deduction,0)<0 or coalesce(p_travel_cost_deduction,0)>b.total_price then raise exception 'Invalid travel-cost deduction'; end if;
 if c.requester_type='provider' and coalesce(p_travel_cost_deduction,0)<>0 then raise exception 'Provider cancellation must result in a full customer refund'; end if;
 if c.requester_type='customer' and b.booking_status in ('awaiting_payment','confirmed') and coalesce(p_travel_cost_deduction,0)<>0 then raise exception 'Cancellation before provider departure must be fully refunded'; end if;
 if c.requester_type='customer' and b.booking_status in ('provider_en_route','in_progress') and coalesce(p_travel_cost_deduction,0)>0 then
  if b.payment_status<>'paid' then raise exception 'Travel costs cannot be deducted from an unpaid booking'; end if;
  if not exists(select 1 from public.move_evidence e where e.booking_id=b.id and e.evidence_phase='travel_cost_receipt' and e.uploaded_by in (select p.owner_user_id from public.move_providers p where p.id=b.provider_id)) then
   raise exception 'A provider travel-cost receipt is required before deducting travel costs';
  end if;
 end if;
 if b.payment_status='processing' then raise exception 'Resolve payment verification before approving cancellation'; end if;
 v_refund:=case when b.payment_status='paid' then b.total_price-coalesce(p_travel_cost_deduction,0) else 0 end;
 if b.payment_status='paid' and v_refund>0 then
  select id into v_payment_id from public.move_payment_records where booking_id=b.id and payment_status='paid' order by created_at desc limit 1;
  if v_payment_id is null then raise exception 'Verified payment record not found'; end if;
  insert into public.move_refund_records(cancellation_request_id,booking_id,payment_record_id,customer_id,amount,refund_status)
  values(c.id,b.id,v_payment_id,b.customer_id,v_refund,'pending');
 end if;
 if b.payment_status='paid' and coalesce(p_travel_cost_deduction,0)>0 then
  insert into public.move_cancellation_compensation_records(cancellation_request_id,booking_id,provider_id,amount,payout_status)
  values(c.id,b.id,b.provider_id,p_travel_cost_deduction,'pending');
 end if;
 update public.move_bookings set booking_status='cancelled',payout_status='held',updated_at=now() where id=b.id;
 update public.move_requests set status='cancelled',updated_at=now() where id=b.request_id;
 update public.move_payout_records set payout_status='held' where booking_id=b.id and payout_status<>'paid';
 update public.move_cancellation_requests
 set status='approved',travel_cost_deduction=coalesce(p_travel_cost_deduction,0),refund_amount=v_refund,
     resolution_notes=btrim(p_notes),reviewed_by=(select auth.uid()),reviewed_at=now(),updated_at=now()
 where id=c.id;
 return true;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.admin_resolve_move_dispute(p_dispute_id uuid, p_resolution text, p_notes text)
 RETURNS boolean
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_booking_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare is_admin_user boolean := coalesce(public.is_admin(),false);
declare is_provider_user boolean := exists (select 1 from public.move_providers p where p.id=old.provider_id and p.owner_user_id=(select auth.uid()));
begin
 if is_admin_user then return new; end if;
 if new.request_id is distinct from old.request_id
    or new.quote_id is distinct from old.quote_id
    or new.customer_id is distinct from old.customer_id
    or new.provider_id is distinct from old.provider_id
    or new.total_price is distinct from old.total_price
    or new.commission_rate is distinct from old.commission_rate
    or new.commission_amount is distinct from old.commission_amount
    or new.provider_amount is distinct from old.provider_amount
    or new.payment_status is distinct from old.payment_status
    or new.payout_status is distinct from old.payout_status then
  raise exception 'Booking financial and ownership fields are protected';
 end if;
 if old.customer_id=(select auth.uid()) then
  if old.booking_status <> 'awaiting_customer_confirmation' or new.booking_status not in ('completed','disputed') then
   raise exception 'Customer completion action is not permitted at this stage';
  end if;
  if old.payment_status <> 'paid' then raise exception 'Payment must be verified before completion'; end if;
  if new.booking_status='completed' then
   if not exists (select 1 from public.move_evidence e where e.booking_id=old.id and e.evidence_phase='after_unloading') then
    raise exception 'Provider completion evidence is required before confirmation';
   end if;
   new.customer_confirmed_at := coalesce(new.customer_confirmed_at,now());
   new.payout_status := 'ready';
  elsif new.booking_status='disputed' then
   if not exists (select 1 from public.move_disputes d where d.booking_id=old.id and d.opened_by=(select auth.uid()) and d.status in ('open','under_review')) then
    raise exception 'Open a dispute before marking this booking disputed';
   end if;
   new.payout_status := 'held';
  end if;
  return new;
 end if;
 if is_provider_user then
  if old.payment_status <> 'paid' then raise exception 'Customer payment must be verified first'; end if;
  if not (
   (old.booking_status='confirmed' and new.booking_status='provider_en_route') or
   (old.booking_status='provider_en_route' and new.booking_status='in_progress') or
   (old.booking_status='in_progress' and new.booking_status='awaiting_customer_confirmation')
  ) then raise exception 'Provider booking status transition is not permitted'; end if;
  if new.booking_status='awaiting_customer_confirmation' then
   if not exists (select 1 from public.move_evidence e where e.booking_id=old.id and e.evidence_phase='after_unloading') then
    raise exception 'After-unloading evidence is required before requesting completion confirmation';
   end if;
   new.completion_evidence_submitted_at := coalesce(new.completion_evidence_submitted_at,now());
  end if;
  return new;
 end if;
 raise exception 'Booking update is not permitted';
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_cancellation_admin_updates()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Only KAA NAMI administrators can review cancellations or refunds'; end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_dispute_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if not coalesce(public.is_admin(),false) and new.status<>'open' then
  raise exception 'New disputes must start open';
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_evidence_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare b public.move_bookings%rowtype; v_provider_owner uuid;
begin
 select * into b from public.move_bookings where id=new.booking_id;
 if not found then raise exception 'Booking not found'; end if;
 select owner_user_id into v_provider_owner from public.move_providers where id=b.provider_id;
 if new.evidence_phase in ('before_loading','after_unloading','travel_cost_receipt') and new.uploaded_by<>v_provider_owner then
  raise exception 'Only the assigned provider can submit provider evidence';
 end if;
 if new.evidence_phase='before_loading' and b.booking_status not in ('confirmed','provider_en_route','in_progress') then
  raise exception 'Before-loading evidence is not accepted at this booking stage';
 end if;
 if new.evidence_phase='after_unloading' and b.booking_status<>'in_progress' then
  raise exception 'After-unloading evidence can only be submitted while the move is in progress';
 end if;
 if new.evidence_phase='travel_cost_receipt' and b.booking_status not in ('provider_en_route','in_progress') then
  raise exception 'Travel-cost receipts can only be uploaded after the provider has departed';
 end if;
 if new.evidence_phase='damage_or_missing_item' and new.uploaded_by not in (b.customer_id,v_provider_owner) then
  raise exception 'Only booking participants can submit damage evidence';
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_payout_account()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if tg_op='INSERT' and not coalesce(public.is_admin(),false) and new.verification_status<>'pending' then
  raise exception 'New payout accounts must be pending verification';
 end if;
 if tg_op='UPDATE' and new.verification_status is distinct from old.verification_status and not coalesce(public.is_admin(),false) then
  raise exception 'Only KAA NAMI can verify payout accounts';
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_provider_profile_changes()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_provider_staff()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if tg_op='INSERT' and not coalesce(public.is_admin(),false) and new.status<>'pending' then
  raise exception 'New company team members must be pending verification';
 end if;
 if tg_op='UPDATE' and new.status is distinct from old.status and not coalesce(public.is_admin(),false) then
  raise exception 'Only KAA NAMI administrators can verify team members';
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_quote_status()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if new.status is distinct from old.status then
  if old.status='submitted' and new.status='withdrawn'
     and exists (select 1 from public.move_providers p where p.id=old.provider_id and p.owner_user_id=(select auth.uid())) then
   return new;
  end if;
  if old.status='submitted' and new.status='accepted'
     and exists (select 1 from public.move_bookings b where b.quote_id=old.id and b.customer_id=(select auth.uid())) then
   return new;
  end if;
  if coalesce(public.is_admin(),false) then return new; end if;
  raise exception 'Quote status transition is not permitted';
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_request_status()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if new.status is distinct from old.status then
  if coalesce(public.is_admin(),false) then return new; end if;
  if old.customer_id=(select auth.uid()) and old.status in ('open','quoted') and new.status='cancelled'
     and not exists (select 1 from public.move_bookings b where b.request_id=old.id) then
   return new;
  end if;
  if old.customer_id=(select auth.uid()) and old.status in ('open','quoted') and new.status='assigned'
     and exists (select 1 from public.move_bookings b join public.move_quotes q on q.id=b.quote_id
                 where b.request_id=old.id and q.status='accepted') then
   return new;
  end if;
  raise exception 'Request status transition is not permitted';
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_review_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if not coalesce(public.is_admin(),false) and new.moderation_status<>'visible' then
  raise exception 'New reviews must use the default moderation status';
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_review_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if not coalesce(public.is_admin(),false) then raise exception 'Only KAA NAMI can moderate reviews'; end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_tracking_event()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare v_customer uuid; v_provider_owner uuid; v_booking_status text;
begin
 select b.customer_id,p.owner_user_id,b.booking_status into v_customer,v_provider_owner,v_booking_status
 from public.move_bookings b join public.move_providers p on p.id=b.provider_id where b.id=new.booking_id;
 if not found then raise exception 'Booking not found'; end if;
 if coalesce(public.is_admin(),false) then return new; end if;
 if new.created_by=(select auth.uid()) and v_customer=(select auth.uid())
    and new.event_type='provider_selected' then return new; end if;
 if new.created_by=(select auth.uid()) and v_customer=(select auth.uid())
    and new.event_type='move_completed' and v_booking_status='completed' then return new; end if;
 if new.created_by=(select auth.uid()) and new.event_type='problem_reported' and v_customer=(select auth.uid()) then return new; end if;
 if new.created_by=(select auth.uid()) and new.event_type in ('provider_on_the_way','moving_in_progress','move_completed')
    and v_provider_owner=(select auth.uid()) then return new; end if;
 raise exception 'You are not allowed to create this tracking event';
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_vehicle_status()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if tg_op='INSERT' and not coalesce(public.is_admin(),false) and new.status<>'pending' then
  raise exception 'New vehicles must be pending verification';
 end if;
 if tg_op='UPDATE' and new.status is distinct from old.status and not coalesce(public.is_admin(),false) then
  raise exception 'Only KAA NAMI administrators can verify vehicle documents';
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_move_verification_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
 if not coalesce(public.is_admin(),false) and new.verification_status<>'pending' then
  raise exception 'Provider verification submissions must start pending';
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.log_move_booking_events()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_event text;
begin
 if tg_op='INSERT' then
  insert into public.move_tracking_events(booking_id,event_type,event_note,created_by)
  values(new.id,'provider_selected','Customer selected a provider quotation',new.customer_id);
  return new;
 end if;
 if new.booking_status is distinct from old.booking_status then
  v_event := case new.booking_status
   when 'provider_en_route' then 'provider_on_the_way'
   when 'in_progress' then 'moving_in_progress'
   when 'awaiting_customer_confirmation' then 'move_completed'
   when 'completed' then 'move_completed'
   when 'disputed' then 'problem_reported'
   else null end;
  if v_event is not null then
   insert into public.move_tracking_events(booking_id,event_type,event_note,created_by)
   values(new.id,v_event,'Booking status changed to '||new.booking_status,auth.uid());
  end if;
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.move_accept_quote(p_quote_id uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare q public.move_quotes%rowtype; r public.move_requests%rowtype; v_booking_id uuid;
begin
 if (select auth.uid()) is null then raise exception 'Sign in required'; end if;
 select * into q from public.move_quotes where id=p_quote_id for update;
 if not found or q.status <> 'submitted' then raise exception 'Quote is no longer available'; end if;
 select * into r from public.move_requests where id=q.request_id for update;
 if not found or r.customer_id <> (select auth.uid()) or r.status not in ('open','quoted') then
  raise exception 'This request cannot accept a quote';
 end if;
 insert into public.move_bookings(request_id,quote_id,customer_id,provider_id,total_price,commission_rate,commission_amount,provider_amount)
 values(r.id,q.id,r.customer_id,q.provider_id,q.total_price,20.00,round(q.total_price*0.20,2),q.total_price-round(q.total_price*0.20,2))
 returning id into v_booking_id;
 update public.move_quotes set status='accepted' where id=q.id;
 update public.move_requests set status='assigned' where id=r.id;
 return v_booking_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.move_submit_payment_reference(p_booking_id uuid, p_provider text, p_reference text)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare b public.move_bookings%rowtype; v_id uuid;
begin
 if (select auth.uid()) is null then raise exception 'Sign in required'; end if;
 select * into b from public.move_bookings where id=p_booking_id for update;
 if not found or b.customer_id <> (select auth.uid()) then raise exception 'Booking not found'; end if;
 if b.booking_status <> 'awaiting_payment' or b.payment_status not in ('pending','failed') then
  raise exception 'This booking is not awaiting payment';
 end if;
 if char_length(btrim(coalesce(p_provider,''))) < 2 or char_length(btrim(coalesce(p_reference,''))) < 5 then
  raise exception 'Enter a valid payment provider and transaction reference';
 end if;
 insert into public.move_payment_records(booking_id,amount,payment_provider,provider_reference,payment_status)
 values(b.id,b.total_price,btrim(p_provider),btrim(p_reference),'processing')
 returning id into v_id;
 return v_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.on_move_payment_verified()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if new.payment_status='paid' and old.payment_status is distinct from 'paid' then
  update public.move_bookings
    set payment_status='paid',booking_status='confirmed',updated_at=now()
    where id=new.booking_id and payment_status in ('pending','processing','failed');
  insert into public.move_tracking_events(booking_id,event_type,event_note,created_by)
  select new.booking_id,'payment_confirmed','Customer payment verified by KAA NAMI',new.verified_by
  where new.verified_by is not null;
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.refresh_move_provider_rating_summary()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if new.reviewee_type='provider' and new.provider_id is not null then
  insert into public.move_provider_rating_summary(provider_id,average_rating,review_count,updated_at)
  select new.provider_id,round(avg(overall_rating)::numeric,2),count(*)::integer,now()
  from public.move_reviews
  where provider_id=new.provider_id and reviewee_type='provider' and moderation_status='visible'
  on conflict(provider_id) do update
   set average_rating=excluded.average_rating,review_count=excluded.review_count,updated_at=excluded.updated_at;
 end if;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.request_move_cancellation(p_booking_id uuid, p_reason text)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare b public.move_bookings%rowtype; v_type text; v_id uuid;
begin
 if (select auth.uid()) is null then raise exception 'Sign in required'; end if;
 if p_reason is null or char_length(btrim(p_reason))<10 or char_length(btrim(p_reason))>2000 then raise exception 'Explain the cancellation reason (10–2000 characters)'; end if;
 select * into b from public.move_bookings where id=p_booking_id for update;
 if not found then raise exception 'Booking not found'; end if;
 if b.booking_status not in ('awaiting_payment','confirmed','provider_en_route','in_progress') then
  raise exception 'This booking can no longer be cancelled through this process';
 end if;
 if b.payment_status='processing' then raise exception 'Payment is being verified. Contact KAA NAMI support before requesting cancellation'; end if;
 if b.customer_id=(select auth.uid()) then v_type:='customer';
 elsif exists(select 1 from public.move_providers p where p.id=b.provider_id and p.owner_user_id=(select auth.uid())) then v_type:='provider';
 else raise exception 'Only the booking customer or assigned provider can request cancellation'; end if;
 select id into v_id from public.move_cancellation_requests where booking_id=b.id and status='pending' limit 1;
 if v_id is not null then return v_id; end if;
 insert into public.move_cancellation_requests(booking_id,requested_by,requester_type,reason,status)
 values(b.id,(select auth.uid()),v_type,btrim(p_reason),'pending') returning id into v_id;
 return v_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.validate_move_booking_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare q public.move_quotes%rowtype; r public.move_requests%rowtype; p public.move_providers%rowtype;
begin
 if new.customer_id is distinct from (select auth.uid()) then raise exception 'Booking customer must be the signed-in customer'; end if;
 select * into q from public.move_quotes where id=new.quote_id for update;
 if not found or q.status <> 'submitted' then raise exception 'Quote is no longer available'; end if;
 select * into r from public.move_requests where id=new.request_id for update;
 if not found or r.customer_id <> (select auth.uid()) or r.id <> q.request_id or r.status not in ('open','quoted') then
  raise exception 'This quote does not belong to an open request owned by you';
 end if;
 select * into p from public.move_providers where id=q.provider_id;
 if not found or p.status <> 'verified' or not (r.services <@ p.services or 'full_service'=any(p.services)) then
  raise exception 'Provider is not currently eligible for all requested services';
 end if;
 if 'transport'=any(r.services) and not exists (
  select 1 from public.move_provider_vehicles v where v.provider_id=p.id and v.status='verified'
 ) then raise exception 'Provider must have a verified vehicle for transport jobs'; end if;
 new.provider_id := q.provider_id;
 new.total_price := q.total_price;
 new.commission_rate := 20.00;
 new.commission_amount := round(q.total_price * 0.20,2);
 new.provider_amount := q.total_price - new.commission_amount;
 return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.validate_move_payout_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare b public.move_bookings%rowtype;
begin
 select * into b from public.move_bookings where id=new.booking_id;
 if not found or b.booking_status <> 'completed' or b.payment_status <> 'paid' then
  raise exception 'Only paid and customer-confirmed bookings can be paid out';
 end if;
 if new.provider_id <> b.provider_id or new.gross_amount <> b.total_price
    or new.commission_rate <> 20.00
    or new.commission_amount <> round(b.total_price*0.20,2)
    or new.net_amount <> b.total_price-round(b.total_price*0.20,2) then
  raise exception 'Payout amounts must match the approved 20 percent commission split';
 end if;
 return new;
end;
$function$
;

drop trigger if exists create_move_payout_after_customer_confirmation on public.move_bookings;
CREATE TRIGGER create_move_payout_after_customer_confirmation AFTER UPDATE OF booking_status ON move_bookings FOR EACH ROW EXECUTE FUNCTION create_move_payout_on_completion();
drop trigger if exists guard_move_booking_update on public.move_bookings;
CREATE TRIGGER guard_move_booking_update BEFORE UPDATE ON move_bookings FOR EACH ROW EXECUTE FUNCTION guard_move_booking_update();
drop trigger if exists log_move_booking_events on public.move_bookings;
CREATE TRIGGER log_move_booking_events AFTER INSERT OR UPDATE OF booking_status ON move_bookings FOR EACH ROW EXECUTE FUNCTION log_move_booking_events();
drop trigger if exists validate_move_booking_insert on public.move_bookings;
CREATE TRIGGER validate_move_booking_insert BEFORE INSERT ON move_bookings FOR EACH ROW EXECUTE FUNCTION validate_move_booking_insert();
drop trigger if exists guard_move_cancellation_comp_update on public.move_cancellation_compensation_records;
CREATE TRIGGER guard_move_cancellation_comp_update BEFORE UPDATE ON move_cancellation_compensation_records FOR EACH ROW EXECUTE FUNCTION guard_move_cancellation_admin_updates();
drop trigger if exists guard_move_cancellation_request_update on public.move_cancellation_requests;
CREATE TRIGGER guard_move_cancellation_request_update BEFORE UPDATE ON move_cancellation_requests FOR EACH ROW EXECUTE FUNCTION guard_move_cancellation_admin_updates();
drop trigger if exists guard_move_dispute_insert on public.move_disputes;
CREATE TRIGGER guard_move_dispute_insert BEFORE INSERT ON move_disputes FOR EACH ROW EXECUTE FUNCTION guard_move_dispute_insert();
drop trigger if exists guard_move_evidence_insert on public.move_evidence;
CREATE TRIGGER guard_move_evidence_insert BEFORE INSERT ON move_evidence FOR EACH ROW EXECUTE FUNCTION guard_move_evidence_insert();
drop trigger if exists on_move_payment_verified on public.move_payment_records;
CREATE TRIGGER on_move_payment_verified AFTER UPDATE OF payment_status ON move_payment_records FOR EACH ROW EXECUTE FUNCTION on_move_payment_verified();
drop trigger if exists guard_move_payout_account on public.move_payout_accounts;
CREATE TRIGGER guard_move_payout_account BEFORE INSERT OR UPDATE ON move_payout_accounts FOR EACH ROW EXECUTE FUNCTION guard_move_payout_account();
drop trigger if exists validate_move_payout_insert on public.move_payout_records;
CREATE TRIGGER validate_move_payout_insert BEFORE INSERT ON move_payout_records FOR EACH ROW EXECUTE FUNCTION validate_move_payout_insert();
drop trigger if exists guard_move_provider_staff on public.move_provider_staff;
CREATE TRIGGER guard_move_provider_staff BEFORE INSERT OR UPDATE ON move_provider_staff FOR EACH ROW EXECUTE FUNCTION guard_move_provider_staff();
drop trigger if exists guard_move_vehicle_status on public.move_provider_vehicles;
CREATE TRIGGER guard_move_vehicle_status BEFORE INSERT OR UPDATE ON move_provider_vehicles FOR EACH ROW EXECUTE FUNCTION guard_move_vehicle_status();
drop trigger if exists guard_move_verification_insert on public.move_provider_verification;
CREATE TRIGGER guard_move_verification_insert BEFORE INSERT ON move_provider_verification FOR EACH ROW EXECUTE FUNCTION guard_move_verification_insert();
drop trigger if exists guard_move_provider_profile_changes on public.move_providers;
CREATE TRIGGER guard_move_provider_profile_changes BEFORE INSERT OR UPDATE ON move_providers FOR EACH ROW EXECUTE FUNCTION guard_move_provider_profile_changes();
drop trigger if exists guard_move_quote_status on public.move_quotes;
CREATE TRIGGER guard_move_quote_status BEFORE UPDATE ON move_quotes FOR EACH ROW EXECUTE FUNCTION guard_move_quote_status();
drop trigger if exists guard_move_refund_record_update on public.move_refund_records;
CREATE TRIGGER guard_move_refund_record_update BEFORE UPDATE ON move_refund_records FOR EACH ROW EXECUTE FUNCTION guard_move_cancellation_admin_updates();
drop trigger if exists guard_move_request_status on public.move_requests;
CREATE TRIGGER guard_move_request_status BEFORE UPDATE ON move_requests FOR EACH ROW EXECUTE FUNCTION guard_move_request_status();
drop trigger if exists guard_move_review_insert on public.move_reviews;
CREATE TRIGGER guard_move_review_insert BEFORE INSERT ON move_reviews FOR EACH ROW EXECUTE FUNCTION guard_move_review_insert();
drop trigger if exists guard_move_review_update on public.move_reviews;
CREATE TRIGGER guard_move_review_update BEFORE UPDATE ON move_reviews FOR EACH ROW EXECUTE FUNCTION guard_move_review_update();
drop trigger if exists refresh_move_provider_rating_summary on public.move_reviews;
CREATE TRIGGER refresh_move_provider_rating_summary AFTER INSERT OR UPDATE OF moderation_status ON move_reviews FOR EACH ROW EXECUTE FUNCTION refresh_move_provider_rating_summary();
drop trigger if exists guard_move_tracking_event on public.move_tracking_events;
CREATE TRIGGER guard_move_tracking_event BEFORE INSERT ON move_tracking_events FOR EACH ROW EXECUTE FUNCTION guard_move_tracking_event();

drop policy if exists move_booking_staff_provider_admin_read on public.move_booking_staff_assignments;
create policy move_booking_staff_provider_admin_read on public.move_booking_staff_assignments as permissive for SELECT to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_booking_staff_assignments.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_booking_staff_provider_insert on public.move_booking_staff_assignments;
create policy move_booking_staff_provider_insert on public.move_booking_staff_assignments as permissive for INSERT to authenticated with check (((assigned_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_booking_staff_assignments.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)) AND (p.provider_type = 'company'::text)))) AND (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_booking_staff_assignments.booking_id) AND (b.provider_id = move_booking_staff_assignments.provider_id) AND (b.booking_status = ANY (ARRAY['confirmed'::text, 'provider_en_route'::text, 'in_progress'::text]))))) AND (EXISTS ( SELECT 1
   FROM move_provider_staff s
  WHERE ((s.id = move_booking_staff_assignments.staff_id) AND (s.provider_id = move_booking_staff_assignments.provider_id) AND (s.status = 'verified'::text))))));
drop policy if exists move_booking_staff_provider_update on public.move_booking_staff_assignments;
create policy move_booking_staff_provider_update on public.move_booking_staff_assignments as permissive for UPDATE to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_booking_staff_assignments.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))) with check ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_booking_staff_assignments.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_bookings_customer_insert on public.move_bookings;
create policy move_bookings_customer_insert on public.move_bookings as permissive for INSERT to authenticated with check (((customer_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM move_requests r
  WHERE ((r.id = move_bookings.request_id) AND (r.customer_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_bookings_participant_read on public.move_bookings;
create policy move_bookings_participant_read on public.move_bookings as permissive for SELECT to authenticated using (((customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_bookings.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_bookings_participant_update on public.move_bookings;
create policy move_bookings_participant_update on public.move_bookings as permissive for UPDATE to authenticated using ((((customer_id = ( SELECT auth.uid() AS uid)) AND (booking_status = 'awaiting_customer_confirmation'::text)) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_bookings.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))) OR ( SELECT is_admin() AS is_admin))) with check ((((customer_id = ( SELECT auth.uid() AS uid)) AND (booking_status = ANY (ARRAY['completed'::text, 'disputed'::text]))) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_bookings.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_cancellation_comp_admin_insert on public.move_cancellation_compensation_records;
create policy move_cancellation_comp_admin_insert on public.move_cancellation_compensation_records as permissive for INSERT to authenticated with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_cancellation_comp_admin_update on public.move_cancellation_compensation_records;
create policy move_cancellation_comp_admin_update on public.move_cancellation_compensation_records as permissive for UPDATE to authenticated using (( SELECT is_admin() AS is_admin)) with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_cancellation_comp_provider_admin_read on public.move_cancellation_compensation_records;
create policy move_cancellation_comp_provider_admin_read on public.move_cancellation_compensation_records as permissive for SELECT to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_cancellation_compensation_records.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_cancellation_requests_admin_update on public.move_cancellation_requests;
create policy move_cancellation_requests_admin_update on public.move_cancellation_requests as permissive for UPDATE to authenticated using (( SELECT is_admin() AS is_admin)) with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_cancellation_requests_participant_insert on public.move_cancellation_requests;
create policy move_cancellation_requests_participant_insert on public.move_cancellation_requests as permissive for INSERT to authenticated with check (((requested_by = ( SELECT auth.uid() AS uid)) AND (status = 'pending'::text) AND (travel_cost_deduction = (0)::numeric) AND (refund_amount = (0)::numeric) AND (resolution_notes IS NULL) AND (reviewed_by IS NULL) AND (reviewed_at IS NULL) AND (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_cancellation_requests.booking_id) AND (((move_cancellation_requests.requester_type = 'customer'::text) AND (b.customer_id = ( SELECT auth.uid() AS uid))) OR ((move_cancellation_requests.requester_type = 'provider'::text) AND (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))))))));
drop policy if exists move_cancellation_requests_participant_read on public.move_cancellation_requests;
create policy move_cancellation_requests_participant_read on public.move_cancellation_requests as permissive for SELECT to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_cancellation_requests.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))))))));
drop policy if exists move_disputes_admin_update on public.move_disputes;
create policy move_disputes_admin_update on public.move_disputes as permissive for UPDATE to authenticated using (( SELECT is_admin() AS is_admin)) with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_disputes_participant_insert on public.move_disputes;
create policy move_disputes_participant_insert on public.move_disputes as permissive for INSERT to authenticated with check (((opened_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_disputes.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))))))));
drop policy if exists move_disputes_participant_read on public.move_disputes;
create policy move_disputes_participant_read on public.move_disputes as permissive for SELECT to authenticated using (((EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_disputes.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_evidence_booking_participant_insert on public.move_evidence;
create policy move_evidence_booking_participant_insert on public.move_evidence as permissive for INSERT to authenticated with check (((uploaded_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_evidence.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))))))));
drop policy if exists move_evidence_booking_participant_read on public.move_evidence;
create policy move_evidence_booking_participant_read on public.move_evidence as permissive for SELECT to authenticated using (((EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_evidence.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_messages_booking_participant_insert on public.move_messages;
create policy move_messages_booking_participant_insert on public.move_messages as permissive for INSERT to authenticated with check (((sender_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_messages.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))))))));
drop policy if exists move_messages_booking_participant_read on public.move_messages;
create policy move_messages_booking_participant_read on public.move_messages as permissive for SELECT to authenticated using (((EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_messages.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_payments_admin_read on public.move_payment_records;
create policy move_payments_admin_read on public.move_payment_records as permissive for SELECT to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_payment_records.booking_id) AND (b.customer_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_payments_admin_update on public.move_payment_records;
create policy move_payments_admin_update on public.move_payment_records as permissive for UPDATE to authenticated using (( SELECT is_admin() AS is_admin)) with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_payments_customer_insert_processing on public.move_payment_records;
create policy move_payments_customer_insert_processing on public.move_payment_records as permissive for INSERT to authenticated with check (((payment_status = 'processing'::text) AND (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_payment_records.booking_id) AND (b.customer_id = ( SELECT auth.uid() AS uid)) AND (b.total_price = move_payment_records.amount) AND (b.booking_status = 'awaiting_payment'::text))))));
drop policy if exists move_payout_accounts_owner_admin on public.move_payout_accounts;
create policy move_payout_accounts_owner_admin on public.move_payout_accounts as permissive for ALL to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_payout_accounts.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))) with check ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_payout_accounts.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_payout_records_admin_insert on public.move_payout_records;
create policy move_payout_records_admin_insert on public.move_payout_records as permissive for INSERT to authenticated with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_payout_records_admin_update on public.move_payout_records;
create policy move_payout_records_admin_update on public.move_payout_records as permissive for UPDATE to authenticated using (( SELECT is_admin() AS is_admin)) with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_payout_records_provider_admin_read on public.move_payout_records;
create policy move_payout_records_provider_admin_read on public.move_payout_records as permissive for SELECT to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_payout_records.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_provider_members_insert_company_owner on public.move_provider_members;
create policy move_provider_members_insert_company_owner on public.move_provider_members as permissive for INSERT to authenticated with check (((member_role = ANY (ARRAY['manager'::text, 'driver'::text, 'worker'::text])) AND (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_members.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)) AND (p.provider_type = 'company'::text))))));
drop policy if exists move_provider_members_read_self_owner_admin on public.move_provider_members;
create policy move_provider_members_read_self_owner_admin on public.move_provider_members as permissive for SELECT to authenticated using (((user_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_members.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_provider_members_update_company_owner_admin on public.move_provider_members;
create policy move_provider_members_update_company_owner_admin on public.move_provider_members as permissive for UPDATE to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_members.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))) with check ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_members.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_provider_rating_summary_read on public.move_provider_rating_summary;
create policy move_provider_rating_summary_read on public.move_provider_rating_summary as permissive for SELECT to authenticated using (true);
drop policy if exists move_provider_staff_company_owner_insert on public.move_provider_staff;
create policy move_provider_staff_company_owner_insert on public.move_provider_staff as permissive for INSERT to authenticated with check (((status = 'pending'::text) AND (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_staff.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)) AND (p.provider_type = 'company'::text))))));
drop policy if exists move_provider_staff_owner_admin_read on public.move_provider_staff;
create policy move_provider_staff_owner_admin_read on public.move_provider_staff as permissive for SELECT to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_staff.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_provider_staff_owner_admin_update on public.move_provider_staff;
create policy move_provider_staff_owner_admin_update on public.move_provider_staff as permissive for UPDATE to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_staff.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))) with check ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_staff.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_provider_vehicles_owner_admin on public.move_provider_vehicles;
create policy move_provider_vehicles_owner_admin on public.move_provider_vehicles as permissive for ALL to authenticated using ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_vehicles.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))) with check ((( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_vehicles.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_provider_verification_admin_update on public.move_provider_verification;
create policy move_provider_verification_admin_update on public.move_provider_verification as permissive for UPDATE to authenticated using (( SELECT is_admin() AS is_admin)) with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_provider_verification_insert_owner on public.move_provider_verification;
create policy move_provider_verification_insert_owner on public.move_provider_verification as permissive for INSERT to authenticated with check (((submitted_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_provider_verification.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_provider_verification_read_owner_admin on public.move_provider_verification;
create policy move_provider_verification_read_owner_admin on public.move_provider_verification as permissive for SELECT to authenticated using (((submitted_by = ( SELECT auth.uid() AS uid)) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_providers_insert_own_pending on public.move_providers;
create policy move_providers_insert_own_pending on public.move_providers as permissive for INSERT to authenticated with check (((owner_user_id = ( SELECT auth.uid() AS uid)) AND (status = 'pending'::text) AND (insurance_status = ANY (ARRAY['uninsured'::text, 'pending_verification'::text]))));
drop policy if exists move_providers_owner_or_admin_update on public.move_providers;
create policy move_providers_owner_or_admin_update on public.move_providers as permissive for UPDATE to authenticated using (((owner_user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT is_admin() AS is_admin))) with check (((owner_user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_providers_read_verified_or_owner on public.move_providers;
create policy move_providers_read_verified_or_owner on public.move_providers as permissive for SELECT to authenticated using (((status = 'verified'::text) OR (owner_user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_quotes_customer_provider_admin_read on public.move_quotes;
create policy move_quotes_customer_provider_admin_read on public.move_quotes as permissive for SELECT to authenticated using (((EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_quotes.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))) OR (EXISTS ( SELECT 1
   FROM move_requests r
  WHERE ((r.id = move_quotes.request_id) AND (r.customer_id = ( SELECT auth.uid() AS uid))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_quotes_participant_update on public.move_quotes;
create policy move_quotes_participant_update on public.move_quotes as permissive for UPDATE to authenticated using (((EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_quotes.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))) OR ((status = 'submitted'::text) AND (EXISTS ( SELECT 1
   FROM move_requests r
  WHERE ((r.id = move_quotes.request_id) AND (r.customer_id = ( SELECT auth.uid() AS uid)))))) OR ( SELECT is_admin() AS is_admin))) with check (((EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_quotes.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))) OR ((status = 'accepted'::text) AND (EXISTS ( SELECT 1
   FROM move_requests r
  WHERE ((r.id = move_quotes.request_id) AND (r.customer_id = ( SELECT auth.uid() AS uid)))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_quotes_verified_provider_insert on public.move_quotes;
create policy move_quotes_verified_provider_insert on public.move_quotes as permissive for INSERT to authenticated with check (((status = 'submitted'::text) AND (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.id = move_quotes.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)) AND (p.status = 'verified'::text) AND (EXISTS ( SELECT 1
           FROM move_requests r
          WHERE ((r.id = move_quotes.request_id) AND (r.status = ANY (ARRAY['open'::text, 'quoted'::text])) AND ((r.services <@ p.services) OR ('full_service'::text = ANY (p.services))) AND ((NOT ('transport'::text = ANY (r.services))) OR (EXISTS ( SELECT 1
                   FROM move_provider_vehicles v
                  WHERE ((v.provider_id = p.id) AND (v.status = 'verified'::text)))))))))))));
drop policy if exists move_refund_records_admin_insert on public.move_refund_records;
create policy move_refund_records_admin_insert on public.move_refund_records as permissive for INSERT to authenticated with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_refund_records_admin_update on public.move_refund_records;
create policy move_refund_records_admin_update on public.move_refund_records as permissive for UPDATE to authenticated using (( SELECT is_admin() AS is_admin)) with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_refund_records_customer_admin_read on public.move_refund_records;
create policy move_refund_records_customer_admin_read on public.move_refund_records as permissive for SELECT to authenticated using (((customer_id = ( SELECT auth.uid() AS uid)) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_private_locations_customer_insert on public.move_request_private_locations;
create policy move_private_locations_customer_insert on public.move_request_private_locations as permissive for INSERT to authenticated with check (((customer_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM move_requests r
  WHERE ((r.id = move_request_private_locations.request_id) AND (r.customer_id = ( SELECT auth.uid() AS uid)))))));
drop policy if exists move_private_locations_customer_or_paid_provider_read on public.move_request_private_locations;
create policy move_private_locations_customer_or_paid_provider_read on public.move_request_private_locations as permissive for SELECT to authenticated using (((customer_id = ( SELECT auth.uid() AS uid)) OR ( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM (move_bookings b
     JOIN move_providers p ON ((p.id = b.provider_id)))
  WHERE ((b.request_id = move_request_private_locations.request_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)) AND (b.payment_status = 'paid'::text))))));
drop policy if exists move_requests_customer_insert on public.move_requests;
create policy move_requests_customer_insert on public.move_requests as permissive for INSERT to authenticated with check (((customer_id = ( SELECT auth.uid() AS uid)) AND (status = ANY (ARRAY['draft'::text, 'open'::text]))));
drop policy if exists move_requests_customer_update on public.move_requests;
drop policy if exists move_requests_customer_or_admin_update on public.move_requests;
create policy move_requests_customer_or_admin_update on public.move_requests as permissive for UPDATE to authenticated using ((((customer_id = ( SELECT auth.uid() AS uid)) AND (status = ANY (ARRAY['draft'::text, 'open'::text, 'quoted'::text]))) OR ( SELECT is_admin() AS is_admin))) with check ((((customer_id = ( SELECT auth.uid() AS uid)) AND (status = ANY (ARRAY['draft'::text, 'open'::text, 'quoted'::text, 'assigned'::text, 'cancelled'::text]))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_requests_customer_verified_provider_admin_read on public.move_requests;
create policy move_requests_customer_verified_provider_admin_read on public.move_requests as permissive for SELECT to authenticated using (((customer_id = ( SELECT auth.uid() AS uid)) OR ((status = ANY (ARRAY['open'::text, 'quoted'::text])) AND (EXISTS ( SELECT 1
   FROM move_providers p
  WHERE ((p.owner_user_id = ( SELECT auth.uid() AS uid)) AND (p.status = 'verified'::text))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_review_reports_admin_update on public.move_review_reports;
create policy move_review_reports_admin_update on public.move_review_reports as permissive for UPDATE to authenticated using (( SELECT is_admin() AS is_admin)) with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_review_reports_participant_insert on public.move_review_reports;
create policy move_review_reports_participant_insert on public.move_review_reports as permissive for INSERT to authenticated with check (((reporter_id = ( SELECT auth.uid() AS uid)) AND (status = 'open'::text) AND (EXISTS ( SELECT 1
   FROM (move_reviews r
     JOIN move_bookings b ON ((b.id = r.booking_id)))
  WHERE ((r.id = move_review_reports.review_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))))))));
drop policy if exists move_review_reports_participant_read on public.move_review_reports;
create policy move_review_reports_participant_read on public.move_review_reports as permissive for SELECT to authenticated using (((reporter_id = ( SELECT auth.uid() AS uid)) OR ( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM (move_reviews r
     JOIN move_bookings b ON ((b.id = r.booking_id)))
  WHERE ((r.id = move_review_reports.review_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))))))));
drop policy if exists move_reviews_admin_update on public.move_reviews;
create policy move_reviews_admin_update on public.move_reviews as permissive for UPDATE to authenticated using (( SELECT is_admin() AS is_admin)) with check (( SELECT is_admin() AS is_admin));
drop policy if exists move_reviews_completed_participant_insert on public.move_reviews;
create policy move_reviews_completed_participant_insert on public.move_reviews as permissive for INSERT to authenticated with check (((reviewer_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_reviews.booking_id) AND (b.booking_status = 'completed'::text) AND (((move_reviews.reviewee_type = 'provider'::text) AND (b.customer_id = ( SELECT auth.uid() AS uid)) AND (b.provider_id = b.provider_id)) OR ((move_reviews.reviewee_type = 'customer'::text) AND (move_reviews.reviewee_user_id = b.customer_id) AND (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))))))));
drop policy if exists move_reviews_participant_read on public.move_reviews;
create policy move_reviews_participant_read on public.move_reviews as permissive for SELECT to authenticated using (((EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_reviews.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_tracking_booking_participant_insert on public.move_tracking_events;
create policy move_tracking_booking_participant_insert on public.move_tracking_events as permissive for INSERT to authenticated with check (((created_by = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_tracking_events.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)))))))))));
drop policy if exists move_tracking_booking_participant_read on public.move_tracking_events;
create policy move_tracking_booking_participant_read on public.move_tracking_events as permissive for SELECT to authenticated using (((EXISTS ( SELECT 1
   FROM move_bookings b
  WHERE ((b.id = move_tracking_events.booking_id) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
           FROM move_providers p
          WHERE ((p.id = b.provider_id) AND (p.owner_user_id = ( SELECT auth.uid() AS uid))))))))) OR ( SELECT is_admin() AS is_admin)));
drop policy if exists move_job_evidence_read_participant on storage.objects;
create policy move_job_evidence_read_participant on storage.objects as permissive for SELECT to authenticated using (((bucket_id = 'move-job-evidence'::text) AND (( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM (move_bookings b
     JOIN move_providers p ON ((p.id = b.provider_id)))
  WHERE ((b.id = ((storage.foldername(objects.name))[1])::uuid) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (p.owner_user_id = ( SELECT auth.uid() AS uid)))))))));
drop policy if exists move_job_evidence_upload_participant on storage.objects;
create policy move_job_evidence_upload_participant on storage.objects as permissive for INSERT to authenticated with check (((bucket_id = 'move-job-evidence'::text) AND ((storage.foldername(name))[2] = (( SELECT auth.uid() AS uid))::text) AND (EXISTS ( SELECT 1
   FROM (move_bookings b
     JOIN move_providers p ON ((p.id = b.provider_id)))
  WHERE ((b.id = ((storage.foldername(objects.name))[1])::uuid) AND ((b.customer_id = ( SELECT auth.uid() AS uid)) OR (p.owner_user_id = ( SELECT auth.uid() AS uid))))))));
drop policy if exists move_provider_private_delete_own on storage.objects;
create policy move_provider_private_delete_own on storage.objects as permissive for DELETE to authenticated using (((bucket_id = 'move-provider-private'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));
drop policy if exists move_provider_private_read_owner_admin on storage.objects;
create policy move_provider_private_read_owner_admin on storage.objects as permissive for SELECT to authenticated using (((bucket_id = 'move-provider-private'::text) AND (((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text) OR ( SELECT is_admin() AS is_admin))));
drop policy if exists move_provider_private_upload_own on storage.objects;
create policy move_provider_private_upload_own on storage.objects as permissive for INSERT to authenticated with check (((bucket_id = 'move-provider-private'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));
drop policy if exists move_request_photos_read_customer_or_paid_provider on storage.objects;
create policy move_request_photos_read_customer_or_paid_provider on storage.objects as permissive for SELECT to authenticated using (((bucket_id = 'move-request-photos'::text) AND (((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text) OR ( SELECT is_admin() AS is_admin) OR (EXISTS ( SELECT 1
   FROM (move_bookings b
     JOIN move_providers p ON ((p.id = b.provider_id)))
  WHERE ((b.request_id = ((storage.foldername(objects.name))[2])::uuid) AND (p.owner_user_id = ( SELECT auth.uid() AS uid)) AND (b.payment_status = 'paid'::text)))))));
drop policy if exists move_request_photos_upload_own on storage.objects;
create policy move_request_photos_upload_own on storage.objects as permissive for INSERT to authenticated with check (((bucket_id = 'move-request-photos'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));

alter table public.move_booking_staff_assignments enable row level security;
alter table public.move_bookings enable row level security;
alter table public.move_cancellation_compensation_records enable row level security;
alter table public.move_cancellation_requests enable row level security;
alter table public.move_disputes enable row level security;
alter table public.move_evidence enable row level security;
alter table public.move_messages enable row level security;
alter table public.move_payment_records enable row level security;
alter table public.move_payout_accounts enable row level security;
alter table public.move_payout_records enable row level security;
alter table public.move_provider_members enable row level security;
alter table public.move_provider_rating_summary enable row level security;
alter table public.move_provider_staff enable row level security;
alter table public.move_provider_vehicles enable row level security;
alter table public.move_provider_verification enable row level security;
alter table public.move_providers enable row level security;
alter table public.move_quotes enable row level security;
alter table public.move_refund_records enable row level security;
alter table public.move_request_private_locations enable row level security;
alter table public.move_requests enable row level security;
alter table public.move_review_reports enable row level security;
alter table public.move_reviews enable row level security;
alter table public.move_tracking_events enable row level security;

grant INSERT (admin_notes, business_document_path, created_at, email, id_document_path, insurance_document_path, insurance_expiry, legal_name, phone, provider_id, reviewed_at, reviewed_by, submitted_by, verification_status) on table public.move_provider_verification to authenticated;
grant INSERT (admin_notes, created_at, details, id, reason, reporter_id, review_id, reviewed_at, reviewed_by, status) on table public.move_review_reports to authenticated;
grant INSERT (amount, booking_id, cancellation_request_id, created_at, customer_id, id, payment_record_id, processed_at, processed_by, refund_reference, refund_status) on table public.move_refund_records to authenticated;
grant INSERT (amount, booking_id, cancellation_request_id, created_at, id, payout_method, payout_reference, payout_status, processed_at, processed_by, provider_id) on table public.move_cancellation_compensation_records to authenticated;
grant INSERT (amount, booking_id, created_at, currency, id, payment_provider, payment_status, provider_reference, verified_at, verified_by) on table public.move_payment_records to authenticated;
grant INSERT (assigned_by, assignment_status, booking_id, created_at, id, provider_id, staff_id) on table public.move_booking_staff_assignments to authenticated;
grant INSERT (belongings_description, created_at, customer_id, customer_notes, destination_area, destination_county, destination_floor, destination_has_lift, destination_town, estimated_item_count, id, moving_date, photo_paths, pickup_area, pickup_county, pickup_floor, pickup_has_lift, pickup_town, preferred_time, services, status, updated_at, urgency) on table public.move_requests to authenticated;
grant INSERT (booking_id, care_rating, communication_rating, conduct_rating, created_at, id, moderation_status, overall_rating, professionalism_rating, provider_id, punctuality_rating, review_text, reviewee_type, reviewee_user_id, reviewer_id, value_rating) on table public.move_reviews to authenticated;
grant INSERT (booking_id, commission_amount, commission_rate, created_at, gross_amount, id, initiated_at, net_amount, paid_at, payout_method, payout_reference, payout_status, provider_id) on table public.move_payout_records to authenticated;
grant INSERT (booking_id, created_at, created_by, event_note, event_type, id) on table public.move_tracking_events to authenticated;
grant INSERT (booking_id, created_at, description, dispute_category, id, opened_by, resolution_notes, resolved_at, resolved_by, status) on table public.move_disputes to authenticated;
grant INSERT (booking_id, created_at, evidence_phase, id, notes, storage_path, uploaded_by) on table public.move_evidence to authenticated;
grant INSERT (booking_id, created_at, id, message_body, sender_id) on table public.move_messages to authenticated;
grant INSERT (booking_id, created_at, id, reason, refund_amount, requested_by, requester_type, resolution_notes, reviewed_at, reviewed_by, status, travel_cost_deduction, updated_at) on table public.move_cancellation_requests to authenticated;
grant INSERT (booking_status, commission_amount, commission_rate, completion_evidence_submitted_at, created_at, customer_confirmed_at, customer_id, id, payment_status, payout_status, provider_amount, provider_id, quote_id, request_id, total_price, updated_at) on table public.move_bookings to authenticated;
grant INSERT (breakdown, created_at, currency, estimated_duration, id, provider_id, provider_message, request_id, status, total_price, valid_until) on table public.move_quotes to authenticated;
grant INSERT (capacity_notes, created_at, id, insurance_document_path, logbook_document_path, make_model, provider_id, registration_number, status, vehicle_type) on table public.move_provider_vehicles to authenticated;
grant INSERT (contact_phone, created_at, customer_id, destination_address, destination_landmark, pickup_address, pickup_landmark, request_id) on table public.move_request_private_locations to authenticated;
grant INSERT (created_at, description, display_name, id, insurance_status, owner_user_id, provider_type, service_counties, service_towns, services, status, team_size, updated_at) on table public.move_providers to authenticated;
grant INSERT (created_at, driver_licence_path, full_name, id, id_document_path, phone, provider_id, staff_role, status, updated_at) on table public.move_provider_staff to authenticated;
grant INSERT (created_at, external_account_token, id, masked_account, payee_name, payout_method, provider_id, updated_at, verification_status) on table public.move_payout_accounts to authenticated;
grant INSERT (created_at, id, member_role, provider_id, status, user_id) on table public.move_provider_members to authenticated;
grant INSERT on table public.move_booking_staff_assignments to authenticated;
grant INSERT on table public.move_bookings to authenticated;
grant INSERT on table public.move_cancellation_compensation_records to authenticated;
grant INSERT on table public.move_cancellation_requests to authenticated;
grant INSERT on table public.move_disputes to authenticated;
grant INSERT on table public.move_evidence to authenticated;
grant INSERT on table public.move_messages to authenticated;
grant INSERT on table public.move_payment_records to authenticated;
grant INSERT on table public.move_payout_accounts to authenticated;
grant INSERT on table public.move_payout_records to authenticated;
grant INSERT on table public.move_provider_members to authenticated;
grant INSERT on table public.move_provider_staff to authenticated;
grant INSERT on table public.move_provider_vehicles to authenticated;
grant INSERT on table public.move_provider_verification to authenticated;
grant INSERT on table public.move_providers to authenticated;
grant INSERT on table public.move_quotes to authenticated;
grant INSERT on table public.move_refund_records to authenticated;
grant INSERT on table public.move_request_private_locations to authenticated;
grant INSERT on table public.move_requests to authenticated;
grant INSERT on table public.move_review_reports to authenticated;
grant INSERT on table public.move_reviews to authenticated;
grant INSERT on table public.move_tracking_events to authenticated;
grant SELECT (admin_notes, business_document_path, created_at, email, id_document_path, insurance_document_path, insurance_expiry, legal_name, phone, provider_id, reviewed_at, reviewed_by, submitted_by, verification_status) on table public.move_provider_verification to authenticated;
grant SELECT (admin_notes, created_at, details, id, reason, reporter_id, review_id, reviewed_at, reviewed_by, status) on table public.move_review_reports to authenticated;
grant SELECT (amount, booking_id, cancellation_request_id, created_at, customer_id, id, payment_record_id, processed_at, processed_by, refund_reference, refund_status) on table public.move_refund_records to authenticated;
grant SELECT (amount, booking_id, cancellation_request_id, created_at, id, payout_method, payout_reference, payout_status, processed_at, processed_by, provider_id) on table public.move_cancellation_compensation_records to authenticated;
grant SELECT (amount, booking_id, created_at, currency, id, payment_provider, payment_status, provider_reference, verified_at, verified_by) on table public.move_payment_records to authenticated;
grant SELECT (assigned_by, assignment_status, booking_id, created_at, id, provider_id, staff_id) on table public.move_booking_staff_assignments to authenticated;
grant SELECT (average_rating, provider_id, review_count, updated_at) on table public.move_provider_rating_summary to authenticated;
grant SELECT (belongings_description, created_at, customer_id, customer_notes, destination_area, destination_county, destination_floor, destination_has_lift, destination_town, estimated_item_count, id, moving_date, photo_paths, pickup_area, pickup_county, pickup_floor, pickup_has_lift, pickup_town, preferred_time, services, status, updated_at, urgency) on table public.move_requests to authenticated;
grant SELECT (booking_id, care_rating, communication_rating, conduct_rating, created_at, id, moderation_status, overall_rating, professionalism_rating, provider_id, punctuality_rating, review_text, reviewee_type, reviewee_user_id, reviewer_id, value_rating) on table public.move_reviews to authenticated;
grant SELECT (booking_id, commission_amount, commission_rate, created_at, gross_amount, id, initiated_at, net_amount, paid_at, payout_method, payout_reference, payout_status, provider_id) on table public.move_payout_records to authenticated;
grant SELECT (booking_id, created_at, created_by, event_note, event_type, id) on table public.move_tracking_events to authenticated;
grant SELECT (booking_id, created_at, description, dispute_category, id, opened_by, resolution_notes, resolved_at, resolved_by, status) on table public.move_disputes to authenticated;
grant SELECT (booking_id, created_at, evidence_phase, id, notes, storage_path, uploaded_by) on table public.move_evidence to authenticated;
grant SELECT (booking_id, created_at, id, message_body, sender_id) on table public.move_messages to authenticated;
grant SELECT (booking_id, created_at, id, reason, refund_amount, requested_by, requester_type, resolution_notes, reviewed_at, reviewed_by, status, travel_cost_deduction, updated_at) on table public.move_cancellation_requests to authenticated;
grant SELECT (booking_status, commission_amount, commission_rate, completion_evidence_submitted_at, created_at, customer_confirmed_at, customer_id, id, payment_status, payout_status, provider_amount, provider_id, quote_id, request_id, total_price, updated_at) on table public.move_bookings to authenticated;
grant SELECT (breakdown, created_at, currency, estimated_duration, id, provider_id, provider_message, request_id, status, total_price, valid_until) on table public.move_quotes to authenticated;
grant SELECT (capacity_notes, created_at, id, insurance_document_path, logbook_document_path, make_model, provider_id, registration_number, status, vehicle_type) on table public.move_provider_vehicles to authenticated;
grant SELECT (contact_phone, created_at, customer_id, destination_address, destination_landmark, pickup_address, pickup_landmark, request_id) on table public.move_request_private_locations to authenticated;
grant SELECT (created_at, description, display_name, id, insurance_status, owner_user_id, provider_type, service_counties, service_towns, services, status, team_size, updated_at) on table public.move_providers to authenticated;
grant SELECT (created_at, driver_licence_path, full_name, id, id_document_path, phone, provider_id, staff_role, status, updated_at) on table public.move_provider_staff to authenticated;
grant SELECT (created_at, external_account_token, id, masked_account, payee_name, payout_method, provider_id, updated_at, verification_status) on table public.move_payout_accounts to authenticated;
grant SELECT (created_at, id, member_role, provider_id, status, user_id) on table public.move_provider_members to authenticated;
grant SELECT on table public.move_booking_staff_assignments to authenticated;
grant SELECT on table public.move_bookings to authenticated;
grant SELECT on table public.move_cancellation_compensation_records to authenticated;
grant SELECT on table public.move_cancellation_requests to authenticated;
grant SELECT on table public.move_disputes to authenticated;
grant SELECT on table public.move_evidence to authenticated;
grant SELECT on table public.move_messages to authenticated;
grant SELECT on table public.move_payment_records to authenticated;
grant SELECT on table public.move_payout_accounts to authenticated;
grant SELECT on table public.move_payout_records to authenticated;
grant SELECT on table public.move_provider_members to authenticated;
grant SELECT on table public.move_provider_rating_summary to authenticated;
grant SELECT on table public.move_provider_staff to authenticated;
grant SELECT on table public.move_provider_vehicles to authenticated;
grant SELECT on table public.move_provider_verification to authenticated;
grant SELECT on table public.move_providers to authenticated;
grant SELECT on table public.move_quotes to authenticated;
grant SELECT on table public.move_refund_records to authenticated;
grant SELECT on table public.move_request_private_locations to authenticated;
grant SELECT on table public.move_requests to authenticated;
grant SELECT on table public.move_review_reports to authenticated;
grant SELECT on table public.move_reviews to authenticated;
grant SELECT on table public.move_tracking_events to authenticated;
grant UPDATE (admin_notes, reviewed_at, reviewed_by, status) on table public.move_review_reports to authenticated;
grant UPDATE (admin_notes, reviewed_at, reviewed_by, verification_status) on table public.move_provider_verification to authenticated;
grant UPDATE (amount, booking_id, created_at, currency, id, payment_provider, payment_status, provider_reference, verified_at, verified_by) on table public.move_payment_records to authenticated;
grant UPDATE (assigned_by, assignment_status, booking_id, created_at, id, provider_id, staff_id) on table public.move_booking_staff_assignments to authenticated;
grant UPDATE (belongings_description, customer_notes, destination_area, destination_county, destination_floor, destination_has_lift, destination_town, estimated_item_count, moving_date, photo_paths, pickup_area, pickup_county, pickup_floor, pickup_has_lift, pickup_town, preferred_time, services, status, urgency) on table public.move_requests to authenticated;
grant update (status, updated_at) on table public.move_requests to authenticated;
grant UPDATE (booking_id, created_at, description, dispute_category, id, opened_by, resolution_notes, resolved_at, resolved_by, status) on table public.move_disputes to authenticated;
grant UPDATE (booking_status, customer_confirmed_at, payment_status, payout_status) on table public.move_bookings to authenticated;
grant UPDATE (capacity_notes, insurance_document_path, logbook_document_path, make_model, registration_number, status, vehicle_type) on table public.move_provider_vehicles to authenticated;
grant UPDATE (created_at, id, member_role, provider_id, status, user_id) on table public.move_provider_members to authenticated;
grant UPDATE (description, display_name, insurance_status, service_counties, service_towns, services, status, team_size) on table public.move_providers to authenticated;
grant UPDATE (driver_licence_path, full_name, id_document_path, phone, staff_role, status) on table public.move_provider_staff to authenticated;
grant UPDATE (external_account_token, masked_account, payee_name, payout_method) on table public.move_payout_accounts to authenticated;
grant UPDATE (initiated_at, paid_at, payout_method, payout_reference, payout_status) on table public.move_payout_records to authenticated;
grant UPDATE (moderation_status) on table public.move_reviews to authenticated;
grant UPDATE (payout_method, payout_reference, payout_status, processed_at, processed_by) on table public.move_cancellation_compensation_records to authenticated;
grant UPDATE (processed_at, processed_by, refund_reference, refund_status) on table public.move_refund_records to authenticated;
grant UPDATE (refund_amount, resolution_notes, reviewed_at, reviewed_by, status, travel_cost_deduction, updated_at) on table public.move_cancellation_requests to authenticated;
grant UPDATE (status) on table public.move_quotes to authenticated;
grant UPDATE on table public.move_booking_staff_assignments to authenticated;
grant UPDATE on table public.move_disputes to authenticated;
grant UPDATE on table public.move_payment_records to authenticated;
grant UPDATE on table public.move_provider_members to authenticated;
revoke all on table public.move_booking_staff_assignments from anon, authenticated;
revoke all on table public.move_bookings from anon, authenticated;
revoke all on table public.move_cancellation_compensation_records from anon, authenticated;
revoke all on table public.move_cancellation_requests from anon, authenticated;
revoke all on table public.move_disputes from anon, authenticated;
revoke all on table public.move_evidence from anon, authenticated;
revoke all on table public.move_messages from anon, authenticated;
revoke all on table public.move_payment_records from anon, authenticated;
revoke all on table public.move_payout_accounts from anon, authenticated;
revoke all on table public.move_payout_records from anon, authenticated;
revoke all on table public.move_provider_members from anon, authenticated;
revoke all on table public.move_provider_rating_summary from anon, authenticated;
revoke all on table public.move_provider_staff from anon, authenticated;
revoke all on table public.move_provider_vehicles from anon, authenticated;
revoke all on table public.move_provider_verification from anon, authenticated;
revoke all on table public.move_providers from anon, authenticated;
revoke all on table public.move_quotes from anon, authenticated;
revoke all on table public.move_refund_records from anon, authenticated;
revoke all on table public.move_request_private_locations from anon, authenticated;
revoke all on table public.move_requests from anon, authenticated;
revoke all on table public.move_review_reports from anon, authenticated;
revoke all on table public.move_reviews from anon, authenticated;
revoke all on table public.move_tracking_events from anon, authenticated;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('move-provider-private','move-provider-private',false,10485760,array['image/jpeg','image/png','image/webp','application/pdf']) on conflict(id) do update set public=excluded.public,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('move-job-evidence','move-job-evidence',false,5242880,array['image/jpeg','image/png','image/webp']) on conflict(id) do update set public=excluded.public,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('move-request-photos','move-request-photos',false,5242880,array['image/jpeg','image/png','image/webp']) on conflict(id) do update set public=excluded.public,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;

revoke all on function public.move_accept_quote(uuid) from public,anon;
grant execute on function public.move_accept_quote(uuid) to authenticated;
revoke all on function public.move_submit_payment_reference(uuid,text,text) from public,anon;
grant execute on function public.move_submit_payment_reference(uuid,text,text) to authenticated;
revoke all on function public.admin_resolve_move_dispute(uuid,text,text) from public,anon;
grant execute on function public.admin_resolve_move_dispute(uuid,text,text) to authenticated;
revoke all on function public.request_move_cancellation(uuid,text) from public,anon;
grant execute on function public.request_move_cancellation(uuid,text) to authenticated;
revoke all on function public.admin_resolve_move_cancellation(uuid,text,numeric,text) from public,anon;
grant execute on function public.admin_resolve_move_cancellation(uuid,text,numeric,text) to authenticated;
revoke all on function public.admin_mark_move_refund_paid(uuid,text) from public,anon;
grant execute on function public.admin_mark_move_refund_paid(uuid,text) to authenticated;
revoke all on function public.admin_mark_move_cancellation_compensation_paid(uuid,text,text) from public,anon;
grant execute on function public.admin_mark_move_cancellation_compensation_paid(uuid,text,text) to authenticated;

CREATE INDEX IF NOT EXISTS move_cancel_comp_processed_by_idx ON public.move_cancellation_compensation_records USING btree (processed_by);
CREATE INDEX IF NOT EXISTS move_cancellation_requests_requested_by_idx ON public.move_cancellation_requests USING btree (requested_by);
CREATE INDEX IF NOT EXISTS move_cancellation_requests_reviewed_by_idx ON public.move_cancellation_requests USING btree (reviewed_by);
CREATE INDEX IF NOT EXISTS move_refund_records_payment_record_idx ON public.move_refund_records USING btree (payment_record_id);
CREATE INDEX IF NOT EXISTS move_refund_records_processed_by_idx ON public.move_refund_records USING btree (processed_by);

DO $do$ BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='move_messages') THEN ALTER PUBLICATION supabase_realtime ADD TABLE public.move_messages; END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='move_tracking_events') THEN ALTER PUBLICATION supabase_realtime ADD TABLE public.move_tracking_events; END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='move_bookings') THEN ALTER PUBLICATION supabase_realtime ADD TABLE public.move_bookings; END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='move_quotes') THEN ALTER PUBLICATION supabase_realtime ADD TABLE public.move_quotes; END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='move_cancellation_requests') THEN ALTER PUBLICATION supabase_realtime ADD TABLE public.move_cancellation_requests; END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='move_refund_records') THEN ALTER PUBLICATION supabase_realtime ADD TABLE public.move_refund_records; END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND schemaname='public' AND tablename='move_cancellation_compensation_records') THEN ALTER PUBLICATION supabase_realtime ADD TABLE public.move_cancellation_compensation_records; END IF;
END $do$;
