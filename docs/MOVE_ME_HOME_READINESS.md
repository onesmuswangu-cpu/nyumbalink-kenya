# KAA NAMI — Move Me Home readiness record

Updated: 2026-12-01
Environment: development only
Release status: NOT READY FOR PUBLIC LAUNCH

## Implemented in the integration branch
- Standalone responsive Move Me Home page linked from the KAA NAMI homepage.
- Customer moving-request form with standard/urgent timing, service selection, pickup/destination details, floors/lifts, belongings description and optional private photos.
- Provider applications for individuals and companies, including private ID, business, insurance and vehicle document uploads.
- Company owner dashboard for adding vehicles and team members; verified staff can be assigned to active bookings. Team members do not yet have separate sign-in accounts.
- Verified provider quotation submission, customer comparison and quote acceptance.
- Server-validated 20% KAA NAMI / 80% provider split.
- Booking chat, realtime message/tracking/quote/booking updates, status timeline, private before/after evidence visible to the customer, optional tenant damage-photo evidence, tenant completion confirmation and 24-hour admin follow-up queue.
- Two-way review forms, provider rating summaries, review reports and an admin moderation queue.
- Admin queues for provider, vehicle and staff verification, payment-reference review, payout records, reported reviews, dispute resolution, cancellation review, refund processing and provider travel-cost compensation. Cancellation decisions can trigger full/partial refund records and evidenced travel-cost compensation; the actual external transfer is still manual.
- Provider earnings summary, payout history and M-Pesa/bank payout-method preferences. Only a masked reference (last four digits) is stored in the preview; full account details are not collected.
- No price estimator: customers receive provider quotations.

## Development database
- 23 Move Me Home tables currently have RLS enabled.
- No anonymous SELECT privilege on those tables; the latest check found no unindexed foreign keys or duplicate permissive policies on the Move Me Home tables. Unused-index notices are expected before real traffic.
- Three private Move Me Home storage buckets: move-provider-private, move-request-photos and move-job-evidence.
- The development property-media bucket is also private. Property photo_urls store object paths; approved listings are served with short-lived signed URLs to anonymous and authenticated renters, while pending photos remain limited to the owner/admin. Setup is documented at database/reference/PROPERTY_MEDIA_DEV_SETUP.sql.
- Realtime publication includes move_messages, move_tracking_events, move_bookings, move_quotes, move_cancellation_requests, move_refund_records and move_cancellation_compensation_records.
- A schema snapshot containing the current development tables, constraints, indexes, functions, triggers, policies, grants, private buckets and Realtime publication is committed at database/reference/MOVE_ME_HOME_DEV_SCHEMA_SNAPSHOT.sql. It was replayed inside a transaction on the current development database and rolled back successfully; a clean disposable-project replay and comparison are still required before any production migration.
- A database trigger now creates the provider's `ready` payout record automatically when a paid booking is confirmed complete by the tenant, provided there is no unresolved dispute. Duplicate payout records are prevented by the unique booking constraint. This is payout bookkeeping only; it does not transfer money.
- Quote-acceptance simulation using two customer accounts and an admin passed in a rolled-back transaction. The test confirmed provider eligibility, booking creation, request assignment and the 20%/80% arithmetic.
- A separate rolled-back RLS test confirmed a company owner can add pending staff and a masked payout preference, but cannot self-verify a staff member.
- Latest Move Me Home and main-page JavaScript syntax checks passed (the main page uses module top-level await); this is not a substitute for real mobile browser testing.
- The full payment-to-completion-to-payout workflow has not yet passed an end-to-end test. A broader simulated payment test was blocked by the tool safety gate and was not retried.
- No real provider documents, real customer moving requests, payments, refunds, payouts or property photos have been created.
- The Supabase Security Advisor still reports 14 authenticated-executable SECURITY DEFINER RPCs in the existing rental workflow and disabled leaked-password protection. The remaining RPCs have explicit role checks and locked search paths but need manual security review; the admin property-review RPC was converted to SECURITY INVOKER with admin/owner RLS. The leaked-password protection setting should be enabled before launch. The earlier no-policy finding on tenant_service_payments has been addressed with an admin-only read policy.

## Quality assurance plan
- Comprehensive role-by-role, rental, Move Me Home, storage/privacy, payment/payout, mobile browser and pilot acceptance tests are listed in docs/PRE_LAUNCH_QA_AND_PILOT_TEST_PLAN.md. These are planned tests, not claimed passes; the checklist must be completed with evidence before release.

## Legal and regulatory gate
- Preliminary Kenya compliance research is committed at docs/KENYA_LAUNCH_COMPLIANCE_RESEARCH.md. It flags potential EARB estate-agent registration requirements for the rental introduction/scout model, ODPC registration and cross-border data-transfer issues, consumer internet-agreement disclosures, and National Payment System Act issues with collecting moving funds and remitting provider shares. Obtain written legal/regulatory sign-off before launch.

## Known launch blockers
1. **Payments:** Official KAA NAMI collection channel and a CBK-authorised payment provider are not connected. Obtain written advice that the marketplace collection and provider remittance structure is lawful before connecting it. The preview must not accept real payments. Webhook/signature verification, reconciliation, refunds and idempotency are still required.
2. **Payouts:** M-Pesa and bank payout integrations, secure payout-account tokenisation, verification and reconciliation are not configured. The app now creates a ready payout record automatically after eligible completion, but actual money transfer remains manual and is not performed by the app.
3. **Cancellations/refunds:** The approved policy is documented, but customer/provider cancellation screens and a complete refund workflow still need implementation and tests.
4. **Disputes/refunds:** Dispute submission and admin resolution decisions are implemented, and disputed payouts are held. Actual full/partial refunds, provider payout reversals after an already-paid payout, customer/provider notification and a complete audited communication workflow remain incomplete.
5. **24-hour process:** The admin queue highlights overdue confirmations. There is no automated reminder or automatic completion; silence must never release payment.
6. **Legal/privacy:** Obtain Kenyan legal review for Data Protection Act obligations, National ID collection/retention, company and worker verification, consumer protection, insurance disclosure/liability, tax and payments. Publish terms, privacy notice and provider agreement.
7. **Operational insurance:** Verify actual insurance documents and expiry before showing an insured badge. The app must not promise cover on behalf of uninsured providers.
8. **Team accounts:** Companies can manage staff rosters and assign verified workers through the owner account. Separate staff login/invitation flows are not built.
9. **Phone contact:** Booking chat is implemented; controlled in-app release of counterpart phone contacts and click-to-call are not yet implemented.
10. **GPS:** Only booking status tracking is implemented. Live GPS is not enabled.
11. **Storage testing:** Private buckets and RLS policies are configured, but real browser uploads, signed URLs, file-size limits and cross-account denial need end-to-end testing.
12. **Browser testing:** JavaScript syntax has been checked. Full mobile browser testing with separate renter, individual provider, company owner, admin and second-customer accounts is still required.
13. **Hosting preview:** The latest integration commit has a successful Vercel status check, but that does not verify the user's Cloudflare Pages preview. The latest page still needs to be confirmed through the Cloudflare Pages dashboard. Do not assume a particular preview URL.
14. **Migration validation:** The development schema snapshot is now committed, but it is an exported reference script rather than a reconciled Supabase CLI migration series. Replay it on a clean disposable development project, verify it matches the current schema and test rollback before any production migration.
15. **Existing rental service:** Re-test all five profile flows, contributor tutorial, request/claim limits, house lead review, tenant fee gate, landlord approval and support links after the new page is deployed to preview.

## Release controls
- Keep GitHub PR #1 as draft and unmerged.
- Keep main, the production baseline branch, production Supabase and the live site untouched.
- Do not set up production payment credentials or process live money during preview testing.
- Public launch requires a final user approval after all blockers are closed.


## Community house-scout listing workflow (development only)
- Approved contributors can submit vacant-house listings anywhere in Kenya; submission is not restricted to the counties/areas in their contributor profile.
- Maximum 5 community listings per Kenya-local calendar day; no cap on the number of approved active listings.
- Each community listing requires 5–10 genuine photos, one optional walkthrough video, availability date, and an owner/authorised-representative permission attestation.
- Owner/representative name, phone and permission method are stored in the private property_private_contacts table; they are not exposed in the public listing view.
- The public website reads from public.available_properties, a security-barrier/security-invoker view that excludes submitter IDs and permission flags. Anonymous users cannot SELECT the base properties table; column-level grants expose only safe listing fields. Private contact details remain in property_private_contacts.
- Property-media and property-video buckets are private. Approved/unexpired media is accessed through short-lived signed URLs; pending media is limited to its owner and admin.
- Admin approval checks the permission attestation, private contact record, availability date and photo count. Approved community listings expire after 7 days and disappear from public search unless the scout reconfirms availability and permission.
- Admin review shows possible duplicate listings and submission timestamps for manual evidence-based resolution; duplicates are not automatically rejected.
- Unverified estate-agent source submissions are blocked. The contributor/scout workflow remains disabled for public launch pending written EARB/legal approval.
- Setup is documented in database/reference/COMMUNITY_SCOUT_PROPERTY_SETUP.sql and database/reference/PROPERTY_MEDIA_DEV_SETUP.sql.
- No community property listings or media have been submitted in the development project. End-to-end Storage upload, signed URL and daily-cap tests remain outstanding.


## Provider document and eligibility safeguards
- Individual provider and company owner National ID documents are mandatory and checked against the private Storage object owner.
- Company accounts must provide a company registration document.
- Every company team member must provide a National ID; anyone assigned as a driver must also provide a driving licence.
- Every registered vehicle must have a logbook or owner-authority document uploaded and verified.
- Providers can be marked insured only by KAA NAMI after a valid insurance document and future expiry date are checked; uninsured providers remain eligible with clear disclosure.
- Providers offering transport or full-service work cannot be activated or submit quotes until at least one vehicle is verified.
- These database checks are in database/reference/MOVE_PROVIDER_VERIFICATION_HARDENING.sql. The script was replayed in a transaction and rolled back on dev; actual Storage uploads and document verification still require browser testing.
