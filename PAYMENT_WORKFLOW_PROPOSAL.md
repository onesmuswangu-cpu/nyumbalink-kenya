# KAA NAMI — tenant introduction payment workflow proposal

Date: 2026-12-01
Status: design only; not applied to Supabase.

## Agreed customer journey
1. Tenant submits a house request free of charge.
2. An approved contributor claims the request and submits a house lead.
3. KAA NAMI verifies the house, rent, availability and landlord willingness; the lead is marked verified.
4. Tenant receives non-private property details and chooses whether to proceed.
5. If the tenant accepts, a pending KSh 2,000 payment record is created and the tenant submits the M-Pesa transaction reference.
6. Payment is verified by an authorised administrator (or a properly configured payment provider).
7. Only after verification can the tenant obtain the landlord contact details and coordinate a viewing.
8. If the landlord cannot confirm the property, no fee is due.
9. A 30% contributor commission (KSh 600) is created from the KSh 2,000 only after payment is verified; it is not an extra tenant charge.

## What already exists
- `tenant_service_payments` has KSh 2,000 / KES constraints, payment status, provider/reference, paid/verified timestamps and verifier.
- The current production trigger creates a pending payment row when a house lead becomes `completed`; the proposed migration removes that legacy trigger and creates the payment row only after tenant acceptance.
- The proposed admin-only verification RPC checks the exact customer-submitted provider/reference, then completes the lead and request.
- A trigger creates the 30% contributor commission only after the payment is paid and verified.
- Customer payment-row visibility is scoped by a function that checks ownership of the underlying house request.

## Missing pieces before online payment can go live
- Customer acceptance marker and RPC.
- Customer-safe introduction details RPC that excludes landlord name and phone.
- Customer payment-reference submission RPC; authenticated users currently have SELECT-only access to the payment table.
- A contact-release RPC that checks ownership, acceptance, `payment_status='paid'` and `verified_at IS NOT NULL` before returning landlord details.
- Admin verification must match the customer's submitted provider/reference and require acceptance.
- A configured payment destination (business Paybill/Till) or Safaricom Daraja integration, including secure server-side credentials and callback verification. No payment destination or gateway configuration was found in the inspected project; do not invent one or place secrets in browser code.

## Proposed implementation design
- Add nullable `accepted_at timestamptz` to `tenant_service_payments` and remove the old payment-on-lead-completion trigger.
- `customer_get_verified_introductions()`: returns only property title, county, town, neighbourhood, property type, rent, fee and payment status for verified leads owned by the current customer. Never return landlord contact fields.
- `customer_accept_service_introduction(lead_id)`: verifies ownership and verified-lead state, then creates a pending payment row with an acceptance timestamp.
- `customer_submit_service_payment_reference(payment_id, provider, reference)`: checks ownership and acceptance, validates a reference, and changes only pending -> processing. It must never mark a payment paid.
- `customer_get_paid_introduction_contact(payment_id)`: returns landlord name/phone only when the current customer owns the request and the payment is paid with a non-null verified timestamp.
- Admin verification stays server-side and checks the exact submitted provider/reference. It then marks the lead/request completed; the existing commission trigger should create KSh 600 commission once.
- The old `create_payment_after_lead_completion` trigger must be removed so payment cannot be created merely by an admin marking a lead complete.
- Rejected/unconfirmed leads must never create a payable introduction or release landlord contact. If availability changes after the tenant has submitted a reference but before verification, the proposed admin rejection flow cancels the pending/processing payment. Any money already received by the business must be refunded manually until a refund integration is designed.

All customer-facing SECURITY DEFINER functions must use an empty/fixed search_path, schema-qualify every object, check `auth.uid()`, verify request ownership, revoke EXECUTE from PUBLIC/anon and grant only to authenticated. No service-role key may be placed in the website.

## Go-live blockers
1. Confirm the official KAA NAMI M-Pesa Paybill/Till and account reference format, or choose Daraja STK Push.
2. Prepare and review the migration/RPCs in a non-production Supabase environment.
3. Test that customer A cannot see customer B's introductions or contacts.
4. Test that no contact is returned before verified payment.
5. Test duplicate payment callbacks/references and commission idempotency.
6. Only then enable the payment UI and consider production changes.

No payment integration has been activated and no money can be collected through this proposal.


## Frontend state
The renter introduction panel is wired to the proposed safe-introduction and post-verification contact-release RPCs. Acceptance and payment-reference actions are guarded by `PAYMENT_CHANNEL_CONFIGURED=false`; no customer can be prompted to send money until official KAA NAMI payment details or a Daraja integration are configured.
