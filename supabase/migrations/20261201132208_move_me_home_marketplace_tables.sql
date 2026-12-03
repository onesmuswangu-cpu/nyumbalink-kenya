
create table if not exists public.move_providers (
 id uuid primary key default gen_random_uuid(),
 owner_user_id uuid not null unique references public.profiles(id) on delete restrict,
 provider_type text not null check (provider_type in ('individual','company')),
 display_name text not null check (char_length(btrim(display_name)) between 2 and 120),
 service_counties text[] not null default '{}', service_towns text[] not null default '{}',
 services text[] not null default '{}', description text,
 team_size integer not null default 1 check (team_size between 1 and 500),
 insurance_status text not null default 'uninsured' check (insurance_status in ('insured','uninsured','pending_verification')),
 status text not null default 'pending' check (status in ('pending','verified','rejected','suspended')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.move_provider_verification (
 provider_id uuid primary key references public.move_providers(id) on delete cascade,
 submitted_by uuid not null references public.profiles(id) on delete restrict,
 legal_name text not null check (char_length(btrim(legal_name)) between 2 and 160),
 phone text not null check (char_length(btrim(phone)) between 7 and 30),
 email text, id_document_path text not null, business_document_path text,
 insurance_document_path text, insurance_expiry date,
 verification_status text not null default 'pending' check (verification_status in ('pending','verified','rejected')),
 admin_notes text, reviewed_by uuid references public.profiles(id), reviewed_at timestamptz,
 created_at timestamptz not null default now()
);
create table if not exists public.move_provider_members (
 id uuid primary key default gen_random_uuid(),
 provider_id uuid not null references public.move_providers(id) on delete cascade,
 user_id uuid not null references public.profiles(id) on delete restrict,
 member_role text not null check (member_role in ('manager','driver','worker')),
 status text not null default 'invited' check (status in ('invited','active','suspended')),
 created_at timestamptz not null default now(), unique(provider_id,user_id)
);
create table if not exists public.move_provider_vehicles (
 id uuid primary key default gen_random_uuid(),
 provider_id uuid not null references public.move_providers(id) on delete cascade,
 vehicle_type text not null check (vehicle_type in ('pickup','van','lorry','other')),
 make_model text, registration_number text not null, capacity_notes text,
 logbook_document_path text, insurance_document_path text,
 status text not null default 'pending' check (status in ('pending','verified','rejected')),
 created_at timestamptz not null default now()
);
create table if not exists public.move_requests (
 id uuid primary key default gen_random_uuid(),
 customer_id uuid not null references public.profiles(id) on delete restrict,
 pickup_county text not null, pickup_town text not null, pickup_area text,
 destination_county text not null, destination_town text not null, destination_area text,
 moving_date date not null, preferred_time text,
 urgency text not null default 'standard' check (urgency in ('standard','urgent')),
 services text[] not null check (cardinality(services) > 0),
 belongings_description text not null,
 estimated_item_count integer check (estimated_item_count is null or estimated_item_count between 1 and 10000),
 pickup_floor integer not null default 0 check (pickup_floor between 0 and 100),
 destination_floor integer not null default 0 check (destination_floor between 0 and 100),
 pickup_has_lift boolean not null default false, destination_has_lift boolean not null default false,
 photo_paths text[] not null default '{}', customer_notes text,
 status text not null default 'open' check (status in ('draft','open','quoted','assigned','in_progress','awaiting_customer_confirmation','completed','disputed','cancelled')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.move_request_private_locations (
 request_id uuid primary key references public.move_requests(id) on delete cascade,
 customer_id uuid not null references public.profiles(id) on delete restrict,
 pickup_address text not null, pickup_landmark text,
 destination_address text not null, destination_landmark text,
 contact_phone text not null, created_at timestamptz not null default now()
);
create table if not exists public.move_quotes (
 id uuid primary key default gen_random_uuid(),
 request_id uuid not null references public.move_requests(id) on delete cascade,
 provider_id uuid not null references public.move_providers(id) on delete restrict,
 total_price numeric(12,2) not null check (total_price > 0),
 currency text not null default 'KES' check (currency = 'KES'),
 breakdown jsonb not null default '{}'::jsonb, provider_message text, estimated_duration text,
 valid_until timestamptz,
 status text not null default 'submitted' check (status in ('submitted','accepted','declined','withdrawn','expired')),
 created_at timestamptz not null default now(), unique(request_id,provider_id)
);
create table if not exists public.move_bookings (
 id uuid primary key default gen_random_uuid(),
 request_id uuid not null unique references public.move_requests(id) on delete restrict,
 quote_id uuid not null unique references public.move_quotes(id) on delete restrict,
 customer_id uuid not null references public.profiles(id) on delete restrict,
 provider_id uuid not null references public.move_providers(id) on delete restrict,
 total_price numeric(12,2) not null check (total_price > 0),
 commission_rate numeric(5,2) not null default 20.00 check (commission_rate = 20.00),
 commission_amount numeric(12,2) not null check (commission_amount >= 0),
 provider_amount numeric(12,2) not null check (provider_amount >= 0),
 payment_status text not null default 'pending' check (payment_status in ('pending','processing','paid','failed','refunded')),
 booking_status text not null default 'awaiting_payment' check (booking_status in ('awaiting_payment','confirmed','provider_en_route','in_progress','awaiting_customer_confirmation','completed','disputed','cancelled')),
 customer_confirmed_at timestamptz, completion_evidence_submitted_at timestamptz,
 payout_status text not null default 'not_ready' check (payout_status in ('not_ready','ready','processing','paid','held','failed')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check (commission_amount + provider_amount = total_price)
);
create table if not exists public.move_messages (
 id uuid primary key default gen_random_uuid(), booking_id uuid not null references public.move_bookings(id) on delete cascade,
 sender_id uuid not null references public.profiles(id) on delete restrict,
 message_body text not null check (char_length(btrim(message_body)) between 1 and 4000),
 created_at timestamptz not null default now()
);
create table if not exists public.move_tracking_events (
 id uuid primary key default gen_random_uuid(), booking_id uuid not null references public.move_bookings(id) on delete cascade,
 event_type text not null check (event_type in ('booking_received','provider_selected','payment_confirmed','provider_on_the_way','moving_in_progress','move_completed','provider_payout_released','problem_reported')),
 event_note text, created_by uuid not null references public.profiles(id) on delete restrict, created_at timestamptz not null default now()
);
create table if not exists public.move_evidence (
 id uuid primary key default gen_random_uuid(), booking_id uuid not null references public.move_bookings(id) on delete cascade,
 uploaded_by uuid not null references public.profiles(id) on delete restrict,
 evidence_phase text not null check (evidence_phase in ('before_loading','after_unloading','damage_or_missing_item','other')),
 storage_path text not null, notes text, created_at timestamptz not null default now()
);
create table if not exists public.move_reviews (
 id uuid primary key default gen_random_uuid(), booking_id uuid not null references public.move_bookings(id) on delete cascade,
 reviewer_id uuid not null references public.profiles(id) on delete restrict,
 reviewee_type text not null check (reviewee_type in ('provider','customer')),
 provider_id uuid references public.move_providers(id) on delete restrict,
 reviewee_user_id uuid references public.profiles(id) on delete restrict,
 overall_rating integer not null check (overall_rating between 1 and 5),
 punctuality_rating integer check (punctuality_rating between 1 and 5),
 care_rating integer check (care_rating between 1 and 5),
 professionalism_rating integer check (professionalism_rating between 1 and 5),
 value_rating integer check (value_rating between 1 and 5),
 communication_rating integer check (communication_rating between 1 and 5),
 conduct_rating integer check (conduct_rating between 1 and 5),
 review_text text,
 moderation_status text not null default 'visible' check (moderation_status in ('visible','reported','under_review','hidden')),
 created_at timestamptz not null default now(),
 unique(booking_id,reviewer_id,reviewee_type),
 check ((reviewee_type='provider' and provider_id is not null and reviewee_user_id is null) or (reviewee_type='customer' and reviewee_user_id is not null and provider_id is null))
);
create table if not exists public.move_disputes (
 id uuid primary key default gen_random_uuid(), booking_id uuid not null references public.move_bookings(id) on delete restrict,
 opened_by uuid not null references public.profiles(id) on delete restrict,
 dispute_category text not null check (dispute_category in ('damage','missing_items','provider_no_show','incomplete_job','payment','other')),
 description text not null check (char_length(btrim(description)) between 10 and 4000),
 status text not null default 'open' check (status in ('open','under_review','resolved_customer','resolved_provider','refund_required','closed')),
 resolution_notes text, resolved_by uuid references public.profiles(id), resolved_at timestamptz, created_at timestamptz not null default now()
);
create table if not exists public.move_payment_records (
 id uuid primary key default gen_random_uuid(), booking_id uuid not null unique references public.move_bookings(id) on delete restrict,
 amount numeric(12,2) not null check (amount > 0), currency text not null default 'KES' check (currency='KES'),
 payment_provider text, provider_reference text unique,
 payment_status text not null default 'pending' check (payment_status in ('pending','processing','paid','failed','refunded')),
 verified_at timestamptz, verified_by uuid references public.profiles(id), created_at timestamptz not null default now()
);
create table if not exists public.move_payout_accounts (
 id uuid primary key default gen_random_uuid(), provider_id uuid not null references public.move_providers(id) on delete cascade,
 payout_method text not null check (payout_method in ('mpesa','bank_transfer')),
 payee_name text not null, masked_account text, external_account_token text,
 verification_status text not null default 'pending' check (verification_status in ('pending','verified','rejected')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check (masked_account is null or char_length(masked_account) <= 40)
);
create table if not exists public.move_payout_records (
 id uuid primary key default gen_random_uuid(), booking_id uuid not null unique references public.move_bookings(id) on delete restrict,
 provider_id uuid not null references public.move_providers(id) on delete restrict,
 gross_amount numeric(12,2) not null check (gross_amount > 0),
 commission_rate numeric(5,2) not null default 20.00 check (commission_rate=20.00),
 commission_amount numeric(12,2) not null check (commission_amount >= 0),
 net_amount numeric(12,2) not null check (net_amount >= 0),
 payout_method text check (payout_method in ('mpesa','bank_transfer')),
 payout_status text not null default 'ready' check (payout_status in ('ready','processing','paid','held','failed')),
 payout_reference text, initiated_at timestamptz, paid_at timestamptz, created_at timestamptz not null default now(),
 check (commission_amount + net_amount = gross_amount)
);
