# KAA NAMI — development audit and pre-launch status

Audit date: 2026-12-02  
Scope: development Supabase project, GitHub integration branch, Cloudflare Pages integration preview, rental marketplace and Move Me Home.  
Production scope: read-only / untouched. No merge, production deployment, live payment activation or public launch was performed.

## Verified in this audit

### Hosting and mobile public pages
- Integration branch: `integration/profile-gateway-2026-12-01`.
- Draft PR #1 remains open, draft and unmerged.
- Latest recorded Cloudflare Pages deployment for commit `da47d09` succeeded.
- Branch preview returned HTTP 200.
- Public homepage inspected in a mobile browser at 375 × 812 px: five profile choices were visible; no horizontal overflow or browser console/page errors were reported.
- Move Me Home page returned HTTP 200 and its public content was readable.
- These checks cover the public pages only, not authenticated dashboards.

### Development database and access controls
- Development Supabase project is active and healthy.
- All 34 public tables have Row Level Security enabled.
- Five Storage buckets are private: property media, property video, Move Me Home request photos, job evidence and provider-private documents.
- Public property browsing uses the safe `available_properties` view. The view exposes public listing fields, not landlord/private contact fields.
- The frontend source uses the development Supabase project and a publishable key; no service-role or secret key literal was found in the inspected main-page source.
- Authenticated table grants are narrower than broad table-level write access on sensitive rental financial tables. Commission records are SELECT-only for authenticated users, scoped by RLS to the contributor or admin.
- Critical security, performance and health issue queries returned no critical findings and no performance/health warnings at audit time.

### Rental introduction and contributor commission
- Tenant introduction fee is constrained to KSh 2,000 and currency KES.
- A verified paid introduction creates one contributor commission using the 30% rule (KSh 600 from KSh 2,000); the service-payment ID is unique.
- Contributor commissions are visible only to their contributor and administrators under RLS.
- Contributor earnings history and admin commission review/payout controls are present in the integration-branch source.
- Added commission state-integrity checks: positive amount, valid status, 0–100 commission rate, review metadata for reviewed states, and payout metadata/reference for paid states.
- A negative database test confirmed a commission cannot be marked paid without payout metadata; the test row was removed and the commission table remained empty.
- Non-admin negative checks against the new admin commission-review and payout RPCs completed without an authorization bypass.
- The UI payment gate remains `PAYMENT_CHANNEL_CONFIGURED=false`. No Paybill/Till, Daraja callback or payment gateway is configured. No real payment can be collected through this preview.

### Security Advisor
- Current Supabase security warnings: 16 authenticated-executable SECURITY DEFINER functions and one disabled leaked-password-protection setting.
- The 16 functions are not anonymous endpoints: the audit confirmed `anon` does not have EXECUTE on them, and their function search paths are fixed to empty.
- Admin operations include an `is_admin()` check. Customer and contributor RPCs check `auth.uid()` and the relevant request/claim ownership or approved-contributor state.
- These warnings still require a final security decision and documented review. Do not blanket-revoke EXECUTE because the application relies on authenticated RPCs.
- Leaked-password protection remains disabled. Supabase documentation states the feature is available on Pro and above and is enabled in Auth settings; it was not changed in this audit.

### Move Me Home safeguards present in schema/source
- Provider applications, private verification documents, vehicles, quotes, bookings, chat, evidence, cancellation requests, disputes, refunds and payout records are represented in the development schema.
- Booking insert validation derives financial values from the provider's stored quote, sets payment to pending, booking to awaiting payment and payout to not ready.
- Provider completion requires provider-owned after-unloading evidence; customer completion requires payment verification and can open a dispute instead of releasing payout.
- Payout records are admin-controlled; payout identity and amount fields are immutable; paid status requires a payout method, reference and timestamp.
- A database trigger synchronizes booking payout status only after an eligible completed and paid booking is marked paid out.
- The public Move Me Home page states that payment is not enabled until the official KAA NAMI payment channel is configured and tested.

## Not yet proven / launch blockers

### Real account and workflow testing
- Development profiles currently comprise one admin and two customer accounts; there are no approved contributor or landlord profiles.
- The main rental tables and Move Me Home booking/payment/payout tables contain no test records.
- Therefore the authenticated renter, contributor, landlord, admin, individual-provider and company-provider workflows have not passed full end-to-end testing.
- Estate-agent and investor screens remain interest/coming-soon experiences, not configured operational dashboards.
- No real Auth signup/confirmation, password recovery, cross-account RLS, property upload, private document upload, signed URL, booking chat, status update, cancellation, refund, dispute or payout transfer test was completed in this audit.
- Notification badges for seven admin queues are present in code (including contributor commissions); they refresh after admin access, on manual refresh and every 45 seconds. Runtime badge counts still need a signed-in admin test.

### Payment and operations
- Rental service payment remains a manual reference-verification design, with no live collection integration.
- Move Me Home has no payment-provider integration, signed webhook/callback verification or live settlement.
- Refund and provider payout transfers are not automated; records and admin controls are not proof that money has moved.
- Do not collect real customer money or enable either payment flow until a CBK-authorised PSP and lawful marketplace settlement arrangement are confirmed in writing.

### Legal, privacy and business readiness
- Kenyan legal drafts are explicitly marked for advocate and data-protection review; they are not approved public terms.
- Obtain written advice on EARB registration and whether the paid rental-introduction/community-scout model requires registration or a registered estate-agent partner.
- Confirm ODPC registration obligations, DPIA screening, privacy notice, retention/deletion schedule, processor agreements and cross-border transfer safeguards.
- Obtain written confirmation from a CBK-authorised payment provider and Kenyan payments lawyer for collection, provider settlement, refunds and reconciliation.
- Have an insurance broker and lawyer review goods-in-transit, motor, worker and platform liability cover and the uninsured-provider disclosure.
- Complete KRA/tax, invoicing, company registration and consumer-protection review.
- Confirm official customer-support contact details and the registered legal entity details before publication.

## Release decision

**NOT READY FOR PUBLIC LAUNCH.**

Development work may continue. Do not merge PR #1, change production Supabase, connect production hosting, activate live payments or launch publicly without the user's separate explicit approval after the final readiness report.


## Additional validation — 2026-12-02

- Confirmed the integration-branch main page points to the development Supabase project `kpprdsdurtsvdcwrlesi`, not production. It contains only a publishable key; no service-role/secret key literal was found.
- Confirmed the public `available_properties` view exposes only approved, unexpired property fields and excludes private owner contact details.
- Confirmed `anon` has only SELECT access to the public `available_properties` view among public-schema tables/views; no anon table grants were found on customer, contributor, landlord, payment or commission tables.
- Confirmed the public view is filtered to `status='approved'` and `expires_at IS NULL OR expires_at > now()`.
- Confirmed tenant service-payment constraints enforce exactly KSh 2,000, KES, one payment record per lead, unique provider references and allowed payment states.
- Confirmed the commission trigger runs after verified tenant payment; a unique service-payment index prevents duplicate contributor commission records.
- Ran a transaction-rolled-back RLS test with two synthetic commission rows: a signed-in customer saw exactly their own commission row and not the other customer's row. The transaction was rolled back; no test commission records remain.
- Ran negative authorization checks as a customer against six admin RPCs (contributor application review, commission review, commission payout, house-lead review, landlord application review and tenant payment verification), and checks against contributor claim and customer introduction ownership. The SQL test blocks completed without an authorization bypass.
- Confirmed sensitive rental tables grant authenticated users SELECT-only for commissions, claims and leads; tenant payment table is admin-read-only; role profile table is SELECT-only to authenticated users.
- Reviewed Move Me Home booking guards: customers cannot set payment or payout status; bookings are priced from a verified stored quote; providers must upload after-unloading evidence before asking for customer completion; customer completion requires paid status and provider evidence; disputes hold payout.
- Reviewed provider verification triggers: new providers/vehicles/staff start pending, and required private ID/business/vehicle documents must exist in the provider-owned private storage folder before verification.

### Additional limitations

- The above SQL checks are database-level tests, not full browser tests with separate authenticated accounts.
- A second automated Playwright pass could not run because the hosted browser runtime did not have the Playwright module available. Do not count that attempt as a browser test.
- Supabase leaked-password protection remains a dashboard Auth setting; it has not been enabled by this work.


## Additional frontend and deployment checks — 2026-12-02

- Compared all explicit frontend Supabase `.select(...)` field lists in `index.html` and `move-me-home.html` against the development database's `information_schema.columns`; no missing selected columns were found.
- Verified the latest integration commit `fed2b30b167a9965d13604a5ed5ebd3d1bd83cf2` passed both the Cloudflare Pages check and Vercel Preview Comments check. The branch remains a draft PR and is not merged.
- The contributor earnings display was corrected so rejected commissions are excluded from total eligible earnings and shown separately as rejected/not payable. This prevents rejected amounts from being counted as earned or payable.
- The integration preview continued to return HTTP 200 after the changes.
- Confirmed the development data tables for rental requests, property submissions, tenant service payments, commissions, Move Me Home requests, bookings, payment records and payout records remain empty. All commission RLS test rows were rolled back.


- Additional transaction-rolled-back RLS test: two synthetic customer house requests were inserted, then a signed-in customer could read exactly their own request and not the other customer's request. The transaction was rolled back.
- Confirmed every public base table has RLS enabled and at least one RLS policy; no table was returned by the missing-RLS/no-policy check.
- The latest documentation-only commit `ab5be417607169e2c72220387e611990985427a8` passed its Cloudflare Pages build check.


## Latest continuation work — 2026-12-02

- Added a Move Me Home admin-tab notification badge and a visible queue summary covering pending provider applications, payment verification, disputes, payouts, vehicle checks, customer confirmations, staff verification, reported reviews, cancellations, refunds and provider compensation.
- Move Me Home queue counts refresh on initial admin load, when the existing realtime subscriptions reload the admin workspace, and every 45 seconds while an admin is signed in. This is periodic/realtime-assisted polling, not a push notification guarantee.
- Corrected contributor earnings totals: rejected commissions are excluded from eligible earnings and shown separately as rejected/not payable.
- Re-ran syntax compilation against the inline module scripts in both `index.html` and `move-me-home.html`; both parsed successfully.
- Latest commit `044c765508ead520c04bed24a3897d844038b8e5` passed Cloudflare Pages deployment and Vercel preview feedback checks.
- Both the KAA NAMI homepage and Move Me Home preview returned HTTP 200 after the build. The Move Me Home page redirected to its canonical `/move-me-home` route.


## Rental introduction and contributor workflow — rollback QA, 2026-12-02

A synthetic end-to-end database workflow was executed inside a transaction and rolled back:

1. Admin-approved a test contributor application.
2. Contributor claimed a test renter request and submitted a lead with permission confirmation.
3. Admin verified the lead.
4. Renter accepted the introduction and submitted a synthetic payment reference.
5. Admin verified the KSh 2,000 tenant service payment.
6. The payment trigger created exactly one KSh 600 pending contributor commission (30%).
7. Admin approved the commission and marked it paid with a unique test payout reference.
8. The renter's paid-introduction RPC returned the landlord contact row.

The final in-transaction assertions passed: payment paid, lead completed, commission KSh 600 and paid, and one contact row returned to the owning renter. No payment was made and the transaction was rolled back.

A separate rollback test confirmed the contributor can claim three active requests, the fourth is rejected with the three-request limit, releasing one claim allows another request to be claimed, and the contributor remains at three active claims.

A repeated negative authorization test as an ordinary customer confirmed all six administrator RPCs reject the caller with an access-required error. Non-contributor access to contributor-only request listing/claiming was also rejected. Wrong-customer paid-contact lookup returned zero rows.

### Test caveats

These were database transaction tests using synthetic records and a development admin context, not browser-based acceptance tests or actual payment-provider settlement. The first attempt at the contact-release assertion did not pass; a corrected, instrumented repeat passed and returned exactly one contact row. The corrected result is the valid test evidence.


## Move Me Home dispute-refund gap closed — 2026-12-02

A review of the dispute-resolution path found that choosing `refund_required` previously marked the dispute and held payout, but did not create a refund record for the admin refund queue. This meant the UI said a refund was required without actually queueing one.

Development migration `20261202130000_move_dispute_refund_queue` fixes this:
- Refund records can now originate from either an approved cancellation or a resolved dispute; a database check requires exactly one source.
- Dispute-origin refund records have a dispute foreign key and a unique index, preventing duplicate refund records for the same dispute.
- When an admin selects `refund_required`, the workflow now checks for a verified paid/partially-refunded payment, calculates the remaining refundable balance after paid and pending refunds, creates a pending refund record, and keeps the provider payout held.
- The existing admin refund queue and `admin_mark_move_refund_paid` action can process the queued refund and record the actual external transfer reference.
- Updated the UI confirmation so it clearly says the refund is queued and must be externally transferred before its reference is recorded.
- Confirmed the new RPC remains SECURITY INVOKER, executable by authenticated users only, and has an explicit admin check.
- Confirmed both website scripts still pass syntax compilation after the UI change.

This workflow has been reviewed statically and the migration/schema verified. A full synthetic Move Me Home payment/dispute browser journey has not yet been completed; no real payment/refund was made.


- A transaction-rolled-back negative authorization test confirmed an ordinary customer cannot call the new dispute-refund resolution RPC; it returned the expected admin-only denial.
- Latest commit `f933cb0505f7a8fcb1c4e9cbf15bdbbed11dc4ad` passed both Cloudflare Pages and Vercel preview checks. The homepage and Move Me Home preview both returned HTTP 200.


## SECURITY DEFINER review — 2026-12-02

Reviewed all 16 functions currently flagged by the Supabase authenticated-SECURITY-DEFINER linter:
- All 16 have an explicitly empty `search_path`.
- All 16 deny EXECUTE to `anon`.
- All 16 remain executable by `authenticated` because the signed-in application needs these RPCs.
- The six admin mutation/payment RPCs explicitly check the caller with `is_admin()` before changing protected records.
- The customer/contributor RPCs use `auth.uid()` and enforce customer ownership, approved-contributor status, or claim ownership as appropriate.
- Separate negative authorization tests confirmed ordinary customers are rejected by the six admin rental/commission/payment functions, contributor-only request listing/claiming, and the new Move Me Home dispute-refund admin RPC.

The linter still reports 16 warnings because it flags any authenticated-executable SECURITY DEFINER function, even when this is intentional and guarded. These are documented residual warnings, not marked as fixed or suppressed. Leaked-password protection remains disabled and still needs to be enabled in the Supabase Auth dashboard.


## Additional pre-launch checks — 2026-12-02 (continued)

- Added the Move Me Home admin-tab notification badge and a queue summary for pending provider applications, payment verification, disputes, payouts, vehicle checks, customer confirmations, staff verification, reported reviews, cancellations, refunds and provider compensation.
- Move Me Home queue counts refresh on initial admin load, through existing realtime-assisted reloads, and every 45 seconds while an admin is signed in. This is not a push-notification guarantee.
- Contributor earnings totals now exclude rejected commissions from payable/eligible totals and show rejected items separately.
- Rechecked the integration branch source: the renter, contributor, landlord, estate-agent and investor profile entry points are present; contributor commission management and earnings strings are present; admin notification refresh code is present.
- The latest documentation commit `788cfc978fb0a1d26de5dc46ce90ddf8d2d53c72` passed its Cloudflare Pages build check and Vercel preview feedback check. The branch preview remains a preview only; no production deployment or merge was performed.
- Read-only page extraction of the homepage and Move Me Home route returned their expected service summaries. A full signed-in/mobile browser acceptance test was not completed: the hosted browser automation environment did not provide its Playwright module and a natural-language inspection attempt timed out. No user credentials were supplied or used.
- Confirmed all seven Move Me Home transactional tables queried for QA remain empty in the development project: requests, providers, bookings, payment records, disputes, refund records and payout records. No synthetic Move Me Home transaction was left behind.
- The new dispute-origin refund queue migration is present in the development migration history. It has been statically reviewed and its admin-only authorization was negatively tested, but its full payment-to-dispute-to-refund-to-payout lifecycle still needs a controlled end-to-end acceptance test.
- Supabase security review still reports the same 16 authenticated-executable SECURITY DEFINER warnings and leaked-password protection disabled. Do not treat either item as cleared. The password-protection setting requires an authorised Supabase Auth dashboard action.
- Production remains untouched. The integration pull request remains open and unmerged.


## Move Me Home access-control review — 2026-12-02 (continued)

- Reviewed the 23 Move Me Home public tables: row-level security is enabled on every table.
- Checked table grants for all `move_*` tables: no `anon` table grants were present; authenticated grants are limited to the operations defined for each table and remain subject to RLS.
- Reviewed the Move Me Home policies for booking participants, providers, staff, payment verification, disputes, evidence, refunds, payout accounts and payout records. Policies consistently scope participant reads/writes through the signed-in user, provider ownership or `is_admin()`; admin-only mutations are guarded.
- Reviewed all six Move Me Home SECURITY DEFINER trigger/helper functions. Each has an explicitly empty `search_path`; payout-paid synchronization explicitly requires an authenticated administrator. These are not the 16 RPC linter warnings listed above.
- Verified that every table used by the Move Me Home admin notification queue exists in the development schema. Queue counts are computed for pending provider applications, payment verification, disputes, payout records, vehicle checks, customer confirmations, staff verification, reported reviews, cancellations, refunds and provider compensation.
- This was a schema, grants and policy review, not a substitute for signed-in browser testing or an independent penetration test. No production database was queried or modified.


## Move Me Home dispute-refund lifecycle test — 2026-12-02

- Completed a controlled synthetic database journey in the development project, entirely inside a transaction that was rolled back: created a synthetic provider; verified placeholder private-ID and vehicle-document storage objects; completed provider and vehicle verification; submitted a quotation; accepted it as the customer; inserted a payment record and verified it as admin; opened a customer dispute; and resolved it using `refund_required`.
- Assertions passed: dispute resolution created one pending refund for the full KSh 10,000 paid amount, the booking remained `disputed`, and provider payout remained `held`.
- The first attempt was correctly blocked by the provider-document guard because no private National ID object existed. The successful controlled test used transaction-only placeholder storage metadata and did not upload or retain document bytes.
- Verified after rollback that the synthetic provider, request, quote, dispute, refund and both placeholder storage objects all had zero remaining rows. No real customer, payment, refund or provider data was changed.
- This closes the database-level dispute-refund queue test, but does not prove the real payment-provider transfer or complete signed-in browser workflow. The refund still requires an authorised external transfer and actual reference entry by an administrator.

- Extended the rollback-only test through the admin refund-completion RPC using a clearly synthetic reference: the refund record changed to `paid`, the linked payment and booking changed to `refunded`, and the provider payout remained `held`. All assertions passed and the transaction was rolled back. This validates database state transitions only; it does not represent a real refund transfer.


## Preview deployment and current advisor recheck — 2026-12-02 (latest)

- Latest integration commit checked: `d73455f28a69409eb4b2ba8ba321c6b41fe61bcd`.
- Cloudflare Pages completed successfully for this exact commit; its deployment check reports `Deployed successfully`. The branch preview URL is `https://integration-profile-gateway.nyumbalink-kenya.pages.dev`.
- Vercel Preview Comments check also completed successfully with no unresolved feedback.
- Fresh mobile-mode page fetches returned HTTP 200 for both the homepage and `/move-me-home`. The homepage displayed the approved KAA NAMI brand copy, all five profile choices, nationwide county filter, rental search and request/listing entry points. The Move Me Home route displayed its booking, provider application and admin workspace sections, and clearly states that payments are not enabled until an official KAA NAMI payment channel is configured and tested.
- Re-ran Supabase Security, Performance and Health issue checks on the development project. Performance and health returned no warnings. Security still reports the same 16 authenticated-executable SECURITY DEFINER warnings and one disabled leaked-password-protection setting. These remain documented; no warning was suppressed or represented as fixed.
- These are preview deployment and page-content checks, not signed-in dashboard/browser acceptance tests. The public page extraction includes hidden authenticated workspace markup and does not prove that any protected dashboard is accessible to an unauthorised visitor.
- Production remains untouched. PR #1 remains open and unmerged. No payment, refund, payout, production migration or public launch was performed.


## Move Me Home completion and payout lifecycle — rollback QA, 2026-12-02

- Completed a second controlled synthetic lifecycle in the development database, entirely inside `BEGIN ... ROLLBACK`.
- Created a synthetic individual provider, placeholder private National ID and vehicle-logbook storage metadata, provider verification, verified vehicle and activated provider. No document bytes were uploaded.
- Created a synthetic customer moving request, provider quote and customer-accepted booking.
- Inserted a synthetic payment record and exercised the payment-verification trigger, which advanced the booking to confirmed/paid.
- Exercised the provider status sequence (en route → in progress), inserted provider-owned after-unloading evidence metadata, and requested customer confirmation.
- Exercised customer completion confirmation. The completion trigger automatically created the provider payout record.
- Assertions passed: KSh 10,000 gross, KSh 2,000 KAA NAMI commission (20%), KSh 8,000 provider net; booking reached completed/paid/payout-ready.
- Exercised administrator payout marking using synthetic rollback-only M-Pesa reference `QA-PAYOUT-ROLLBACK-001`. Payout record became paid and the synchronization trigger marked the booking payout status paid.
- After rollback, checked all test provider, request, quote, booking, payment, payout and placeholder storage rows; every count was zero. No real payment or provider payout occurred.
- This validates database state transitions and trigger behavior only. It does not validate live M-Pesa settlement, payment callbacks, actual provider identity, or signed-in browser workflows.


## Landlord application and property publication — rollback QA, 2026-12-02

- Ran a synthetic landlord workflow inside a transaction and rolled it back.
- A customer submitted a landlord application with ownership/permission confirmation.
- Admin review approved the application through `admin_review_landlord_application`; the role-change audit path ran and the profile role became landlord inside the transaction.
- The approved landlord submitted an owner property listing; admin approved it through `admin_set_property_status`.
- Assertions passed: the approved property appeared in the `available_properties` safe public view with its public listing fields.
- Confirmed the public view schema does not contain submitter ID or landlord/owner contact columns.
- Transaction rolled back. No synthetic landlord application, role change, property listing or audit row was retained.
- This validates database workflow and view shape, not browser form uploads or signed-in dashboard usability.


## Community scout listing approval guard defect fixed — 2026-12-02

- The first rollback-only community scout acceptance test exposed a real trigger conflict: `admin_set_property_status` attempted to set status=approved and the initial seven-day expiry together, while `guard_community_property_reconfirmation` rejected any simultaneous status change. The test failed before completion; its transaction was not retained.
- Applied development migration `20261202111837_fix_community_listing_approval_guard` and committed the same migration to the integration branch.
- The guard now permits only an administrator's pending → approved transition when assigning the initial expiry, and still checks owner permission, availability date, 5–10 photos, private owner contact and a maximum seven-day initial expiry.
- Existing contributor reconfirmation remains limited to the original listing owner (or admin), keeps status and ownership unchanged, requires renewed permission, and cannot extend beyond seven days plus the small clock tolerance.
- Re-ran the rollback-only community scout workflow after the fix. Assertions passed for contributor approval, five-photo listing submission, admin approval, sixth same-day submission blocked at the five/day limit, and owner reconfirmation extending expiry within seven days.
- The test transaction was rolled back. No synthetic contributor application, profile role change, listings, private contacts or storage placeholder objects were retained.
- This is database-level QA; actual browser photo uploads and signed-in contributor/admin interaction still require separate acceptance testing.


## Post-fix security and deployment verification — 2026-12-02

- Confirmed all 34 public base tables in the development project have RLS enabled (34/34; zero missing).
- Re-ran Supabase Security Advisor: the same 16 intentional-but-linter-flagged authenticated SECURITY DEFINER RPCs and the disabled leaked-password-protection setting remain. No attempt was made to suppress or mislabel these findings.
- Re-ran the Performance issue check: no warnings returned.
- The community listing guard migration is present in development migration history.
- Latest integration commit at this check, `3b4572c2fc98a6c54ce56180dbd62e9524277bc5`, passed Cloudflare Pages deployment and Vercel preview feedback checks. Cloudflare reported “Deployed successfully”; the branch preview is reachable at the integration URL.
- Mobile-mode page extraction of both public routes returned the expected homepage and Move Me Home sections. The extraction includes hidden dashboard markup and cannot by itself establish rendered mobile layout or authenticated dashboard access. Signed-in browser acceptance testing remains open.
- Production remains untouched; PR #1 remains draft and unmerged.


## Move Me Home private address access test — rollback RLS QA, 2026-12-02

- Ran a transaction-rolled-back test with a synthetic moving request and private pickup/destination address row, using the `authenticated` database role so RLS policies were enforced.
- The signed-in customer could read exactly their own private address row.
- An unrelated signed-in account (not the assigned provider) received zero rows before any paid booking.
- The administrator could read the row for support/review.
- The transaction was rolled back; no synthetic moving request or private location record remains.
- Static policy review also confirmed the assigned provider's read condition requires a booking for that request, provider ownership, and verified paid payment status. The private-location table grants authenticated users SELECT/INSERT only; no authenticated UPDATE/DELETE grants were present.


## Source and compliance review continuation — 2026-12-02

- Rechecked both frontend entry files, `index.html` and `move-me-home.html`: each points only to the development Supabase project `kpprdsdurtsvdcwrlesi`; neither contains the production project reference, a service-role key literal, or a service-role secret-key pattern.
- Updated `docs/KENYA_LAUNCH_COMPLIANCE_RESEARCH.md` against current primary sources:
  - Estate Agents Act consolidated version dated 20 June 2025: the definition of practising includes bringing a prospective lessor and lessee together and payment for those acts; the community-contributor commission model needs an EARB/legal opinion.
  - National Payment System Act consolidated version dated 4 November 2025: sections 11–12 are the current statutory starting point for third-party payments and PSP authorisation.
  - CBK's September 2026 National Payment System Bill/Policy are labelled drafts, not treated as enacted law.
  - ODPC's 2026 cross-border guidance treats foreign cloud hosting as a cross-border transfer, classifies property details as sensitive personal data, and describes explicit consent plus appropriate safeguards for cross-border transfer of sensitive data. It also clarifies that localisation is tied to specified strategic-state-interest processing, not a blanket rule for all private-sector data.
  - Consumer Protection Act section 17(4) and (6) make the detailed internet/remote agreement provisions subject to a prescribed monetary threshold. This research did not confirm an enacted instrument setting that threshold; the checklist now flags this for counsel instead of implying those provisions necessarily apply to every low-value transaction.
- These are legal issue-spotting updates, not legal advice or professional sign-off. Production remains untouched.


## Supabase migration history reconciled to source control — 2026-12-02

- Read the applied migration records from the isolated development project's `supabase_migrations.schema_migrations` table.
- Restored all 66 applied migration versions as ordered SQL files under `supabase/migrations/`; a path/version comparison returned 66 files for 66 database migration versions, with zero missing versions and zero extra versioned SQL files.
- Corrected two migration filenames that previously used a timestamp different from the recorded applied version; updated the existing payout migration to match the recorded SQL.
- Sanitised the one-time first-admin bootstrap migration: the versioned migration now preserves only the portable profile-role guard function and does not attempt to promote a user during a fresh schema replay.
- Added `supabase/manual/dev_first_admin_bootstrap.sql` for a future isolated development project. It requires an explicit confirmed Auth-user UUID, refuses to run if an admin already exists, and is not part of automatic migrations.
- Added `supabase/migrations/README.md` documenting ordering, bootstrap separation and production safety.
- No migration was re-applied to the current development project during this source reconciliation. A full replay on a second clean disposable Supabase project remains untested; no second project was provisioned.


- Follow-up source parity check: all 65 portable migration files were fetched back from the integration branch and compared byte-for-byte with their recorded SQL statements in the development migration history; all 65 matched. The remaining versioned file is the intentionally sanitised first-admin role-guard migration; its function body was checked against the current development function definition. This confirms source parity, not a clean-project replay.


## Password recovery flow added — 2026-12-02

- Added a “Forgot password?” entry point to the KAA NAMI sign-in flow and Move Me Home sign-in panel.
- Both pages call Supabase Auth `resetPasswordForEmail` and direct the recovery link back to the current site origin.
- The main KAA NAMI page now handles the Supabase `PASSWORD_RECOVERY` event, prompts for a new password and confirmation, calls `updateUser({ password })`, and returns the user to login.
- Reset-email errors are handled in the UI; the success message does not reveal whether an email address is registered.
- Development preview build checks passed for the initial implementation commit. The follow-up error-handling fix is committed separately and is awaiting its deployment check at the time of this note.
- Not yet proven: actual email delivery, token exchange, password update in a real browser, and the Supabase Auth URL Configuration allowlist. The development preview origin must be allowlisted in Supabase Auth Redirect URLs; production origins must be added separately before launch. No password reset was sent to a real user during this work.


- Browser-preview smoke test after deployment: opened the public homepage login modal and confirmed the visible “Forgot password?” link; opened the Move Me Home login panel and confirmed its visible “Forgot password?” button. No email, password or form submission was used. The logged-out homepage browser output did not show the private admin workspace.
- Cloudflare Pages and Vercel checks passed for the password-recovery code commit. The later documentation-only commit does not change the app code.


## Move Me Home cancellation, refund and travel-cost compensation — rollback QA, 2026-12-02

- Completed two synthetic cancellation journeys in the development database inside one transaction that was rolled back.
- Pre-departure customer cancellation: verified KSh 10,000 payment, customer cancellation request, admin approval with zero deduction, full KSh 10,000 refund queued and marked paid using a synthetic reference. Assertions passed: booking cancelled, payment refunded and provider payout held.
- Post-departure customer cancellation: verified KSh 10,000 payment, provider marked en route, provider-owned travel-cost receipt metadata added, customer cancellation request, admin approval with KSh 1,000 evidenced travel-cost deduction, KSh 9,000 refund queued and marked paid, and KSh 1,000 provider compensation queued and marked paid using synthetic references.
- Assertions passed: post-departure payment status became partially_refunded, booking remained cancelled, provider payout remained held, and the compensation record stored the synthetic payout method/reference.
- The transaction was rolled back. Follow-up counts confirmed zero synthetic provider, request, quote, cancellation, refund, compensation or placeholder storage rows remained. No real refund or compensation transfer occurred.
- This validates database workflow/state transitions only. Actual payment-provider refunds and provider compensation transfers remain manual external operations and have not been tested.


## Move Me Home company-provider team assignment — rollback QA, 2026-12-02

- Completed a synthetic company-provider workflow inside a transaction and rolled it back.
- Created a company provider with placeholder private ID and company-registration document metadata, verified both as admin, and activated the provider.
- Added a pending team member with placeholder private document metadata, verified the member as admin, and created a moving request/quote/confirmed paid booking.
- Switched to the authenticated company-owner role and inserted a booking staff assignment. The owner-scoped RLS policy accepted the assignment only for the same company, its booking and a verified team member.
- Assertions passed. Follow-up counts confirmed zero synthetic company provider, staff, assignment, request or placeholder storage rows remained.
- This validates database onboarding/assignment state only. Real document uploads, staff invitations/login accounts and staff mobile/browser workflows remain untested; staff members currently do not receive separate login accounts.


## Move Me Home review moderation and rating summary — rollback QA, 2026-12-02

- A synthetic review workflow exposed a defect when an administrator hid the last visible provider review: the rating-summary trigger attempted to insert a NULL average with a zero review count, violating the summary table's NOT NULL constraint and aborting moderation.
- Applied development migration `20261202114101_fix_empty_move_provider_rating_summary` and committed the matching migration source file.
- The trigger now recalculates visible reviews and deletes the provider rating-summary row when no visible reviews remain; otherwise it upserts the current average and count.
- Re-ran the rollback-only review workflow: a customer review before booking completion was blocked by RLS; after verified payment, provider completion evidence and customer confirmation, both customer-to-provider and provider-to-customer reviews were accepted; a participant report was submitted; admin moderation hid the reported review and resolved the report; the public rating summary correctly dropped to zero rows.
- All assertions passed after the fix. Follow-up counts confirmed zero synthetic provider, reviews, reports, request or placeholder storage objects remained.
- This validates database review and moderation state only; browser UX, abuse-report handling and actual customer/provider review content remain to be acceptance-tested.


## Move Me Home provider-favour dispute resolution — rollback QA, 2026-12-02

- Completed a separate synthetic dispute journey in the development project inside a transaction that was rolled back.
- Created a verified individual provider, accepted quote and verified KSh 8,000 payment; provider advanced through en-route and in-progress, submitted after-unloading evidence, and the customer opened a dispute.
- Admin resolved the dispute as `resolved_provider`.
- Assertions passed: dispute status stored as resolved_provider, booking moved to completed, payment remained paid, payout status and payout record moved to ready, and no refund record was created.
- Follow-up counts confirmed zero synthetic provider, dispute, request or placeholder storage rows remained.
- No provider payout was transferred. This validates the database state transition only; actual payout settlement remains external and untested.


## Documentation reconciliation — 2026-12-02

- Corrected the community-listing approval-guard migration reference above to the actual applied/source-controlled version `20261202111837_fix_community_listing_approval_guard`. An earlier note used an incorrect timestamp; the development migration history and integration-branch filename use `20261202111837`.
- The separate QA pilot checklist has been reconciled with the later rollback-only Move Me Home tests. Those database tests passed; authenticated browser/mobile acceptance, private Storage upload/signed-URL tests, live PSP callbacks, real refunds and real payouts remain outstanding.
- The current Security Advisor count remains 16 authenticated-executable SECURITY DEFINER warnings plus disabled leaked-password protection. The warnings remain visible and documented; they have not been suppressed.
- This documentation update does not change application code, development database state, production hosting or production Supabase.


## Fresh Supabase security verification — 2026-12-02 17:04 EAT

- Re-ran the current Supabase issue checks against the isolated development project. Security, performance and health checks all completed. The only warning findings returned were leaked-password protection disabled (1) and authenticated-executable SECURITY DEFINER functions (16); no performance or health warnings were returned.
- Queried all public-schema SECURITY DEFINER functions directly: 24 functions were found. All 24 have an explicitly empty `search_path` setting; none grants EXECUTE to `anon`.
- Of those 24 functions, 16 are executable by `authenticated`; the remaining eight are not executable by either `anon` or `authenticated` and are internal trigger/helper functions. Each of the 16 authenticated-callable functions references `auth.uid()` in its function definition. The six admin mutation functions also reference the `is_admin()` authorization helper. This is a structural verification, not a substitute for the separate rollback authorization tests or a full manual code audit.
- No SQL changes were made during this verification. Leaked-password protection remains a dashboard-only owner action. The 16 linter warnings remain visible and are not suppressed.
- Scope remained development-only. Production Supabase, production hosting, payment settings and customer data were not accessed or changed.

## Supabase Storage access review — 2026-12-03

Read-only review of the isolated development project `kpprdsdurtsvdcwrlesi`; no storage settings, policies, objects or production resources were changed.

- All five configured buckets are private: `property-media` (5 MB images), `property-video` (50 MB MP4/MOV/WebM), `move-request-photos` (5 MB images), `move-job-evidence` (5 MB images), and `move-provider-private` (10 MB images/PDFs).
- Row Level Security is enabled on both `storage.objects` and `storage.buckets`. The bucket table has no RLS policies; object access is controlled by bucket-specific object policies.
- Anonymous object SELECT policies exist only for `property-media` and `property-video`, and only when the path is referenced by `available_properties`. That view is marked `security_invoker=true` and `security_barrier=true`, and filters to approved, unexpired properties.
- Authenticated property-media/video reads are limited to the owner, an administrator, or a currently approved/unexpired listing. The frontend uses signed URLs for public listing photos (15 minutes) and walkthrough videos (30 minutes), rather than requiring public buckets.
- `move-provider-private` reads are limited to the owning user and administrators. The frontend uses 2-minute signed links for admin document review.
- `move-job-evidence` reads are limited to the booking customer, assigned provider owner, or administrator. Upload paths include booking ID and uploader ID; the frontend uses 5-minute signed links for customer evidence viewing.
- `move-request-photos` reads are limited to the customer, administrator, or provider owner with a paid booking for that request. No anonymous read policy exists.
- Upload flows inspected use `upsert:false`; no object UPDATE policy is currently defined or needed for those create-only upload calls.
- The current development `storage.objects` table contains zero objects. Therefore policy definitions and frontend URL generation were reviewed, but real upload, cross-account download denial, signed-link expiry and file rendering have not yet been exercised with actual test objects and separate authenticated sessions.
- Frontend follow-up: provider request cards currently do not generate/render signed URLs for the request photos, even though the storage policy permits an assigned paid provider to read them. Treat this as a missing UI integration, not an access-control bypass; verify intended use before implementing.
- No Storage changes were made. Next validation requires controlled synthetic test files and separate signed-in customer/provider/admin sessions, followed by explicit cleanup of every test object.


## Technical continuation — paid-provider request-photo access and least-data query, 2026-12-03

- Fixed the Move Me Home customer request list so customers can view their own uploaded moving-request photos through 5-minute signed URLs from the private `move-request-photos` bucket.
- Fixed the assigned provider booking card so customer moving-request photos are requested only when the booking payment status is `paid`. Signed URL generation is still subject to the storage SELECT policy, which requires a matching booking for that request, the provider's ownership of the assigned provider profile, and paid status. Links expire after 5 minutes.
- Reduced the provider's open-request query from `select('*')` to an explicit field list. It no longer retrieves customer IDs, private photo paths, or other unused columns during pre-booking browsing.
- Re-fetched both integration HTML files and ran JavaScript syntax compilation of their inline module bodies after stubbing the single external Supabase SDK import and wrapping top-level await. Both pages passed syntax compilation.
- Cloudflare Pages check for the integration commit `84141b1` completed successfully before the follow-up least-data query change. The branch preview routes returned HTTP 200 and contained expected KAA NAMI and Move Me Home content after that earlier fix. The latest least-data query commit requires its own deployment check.
- Read-only development database recheck: 34/34 public base tables have RLS enabled; all five storage buckets are private with the expected size/MIME restrictions; storage currently contains zero objects; 66 migration records are present.
- Function security recheck: 24 public SECURITY DEFINER functions have an explicit empty search_path; none is executable by anon; 16 are executable by authenticated users and remain individually reviewed/guarded. Supabase Advisor still reports the 16 authenticated SECURITY DEFINER warnings plus leaked-password protection disabled. These warnings are documented, not suppressed.
- Supabase Advisor also reports 45 unused-index informational findings in the currently lightly populated development database. Do not drop these indexes solely on that basis; reassess with representative production-like workload and query plans.
- The interactive browser smoke-test attempt timed out. Static preview retrieval succeeded, but no new signed-in end-to-end browser test was completed.
- Actual Storage object upload, image rendering, cross-account denial, signed-link expiry and deletion behaviour remain unproven because the development buckets contain zero objects and a signed-in user-controlled acceptance test has not yet been performed. Do not create fake object metadata directly in `storage.objects`.
- No schema, RLS, bucket, Auth, payment or production setting was changed by this continuation. All changes are integration-branch frontend code and documentation only.


## Moving-request photo workflow and failed-submission privacy cleanup — 2026-12-03

- Customer moving-request cards now render their own private request photos using 5-minute signed URLs.
- Paid assigned provider booking cards now attempt to render request photos only when the booking payment status is `paid`; Storage RLS still requires the provider profile owner to match the authenticated user and the booking request ID to match the object path.
- Provider open-request browsing now selects only the fields needed to quote. It no longer fetches customer IDs, private photo paths or unused customer fields before a booking.
- Moving-request photo types and size are validated before a database request is created. If request creation fails after the request row exists, already-uploaded request photos are removed, the unbooked request is marked cancelled, and its private pickup/destination location row is deleted.
- Added development-only migration `20261203092739_allow_customer_cleanup_cancelled_unbooked_move_locations` plus `20261203092806_grant_cancelled_move_location_cleanup`. The DELETE policy permits only the customer who owns a cancelled request with no booking to delete that request's private location. Authenticated DELETE table privilege is granted only to enable this policy; RLS remains the row-level restriction.
- Rollback QA under the authenticated role exercised creation of a synthetic request and private location, cancellation, and deletion. The first attempt exposed the missing table DELETE grant; the grant was added and the retry completed without error. Follow-up checks confirmed the policy and privilege exist and zero synthetic request/location rows remain.
- Development migration history now contains 68 versions, and both new migration source files are in the integration branch. The migration README was updated to 68.
- Both frontend inline JavaScript module bodies passed syntax compilation after the latest UI and cleanup changes.
- Existing limitations remain: actual file upload/rendering, signed-link expiry, cross-account denial with separate signed-in accounts, and full signed-in dashboard acceptance still require user-controlled Android acceptance because development Storage contains zero objects and the interactive browser smoke test timed out.
- These two database migrations affect only development project `kpprdsdurtsvdcwrlesi`. Production Supabase and the live website remain untouched. PR #1 remains draft and unmerged.


## Upload failure cleanup and pending provider application recovery — 2026-12-03

- Landlord property-photo submission now removes uploaded private property photos if the subsequent property-row insert fails.
- Move Me Home request creation validates all selected photos before creating a request. If a later step fails, it removes any uploaded request photos, marks the unbooked request cancelled and deletes its private pickup/destination location.
- Move Me Home provider application, vehicle document, company staff document, provider job evidence and customer damage-evidence flows now remove uploaded private files when their corresponding database insert fails.
- Provider application failure after profile creation now attempts to remove uploaded files and delete the owner's incomplete pending provider profile, rather than leaving a pending profile that hides the application form.
- Added development-only migrations `20261203092946_allow_owner_cleanup_pending_provider_without_activity` and `20261203093026_remove_recursive_provider_cleanup_policy_checks`. The final RLS DELETE policy permits an owner to delete only their own pending provider profile. Operational foreign keys with RESTRICT semantics prevent deletion if bookings, quotes, reviews, payouts, staff assignments or compensation records reference the provider. The policy deliberately avoids querying child tables because their RLS policies reference provider ownership and caused recursive RLS evaluation during the first rollback test.
- Authenticated users have DELETE privilege on `move_providers` only under that RLS policy; the authenticated role has no UPDATE privilege on `move_providers`, so it cannot self-approve by changing status.
- Rollback QA created a synthetic pending provider profile, switched to an unrelated authenticated identity and confirmed that identity could not delete it, then switched back to the owner and confirmed owner cleanup succeeded. No synthetic provider rows remain. The recursive-policy attempt was corrected before final verification.
- Development migration history now contains 70 versions. The migration README reflects the count and explains the final cleanup policies.
- Both frontend inline JavaScript module bodies passed syntax compilation after these changes. Cloudflare Pages previously deployed the preceding commit successfully; the newest code/doc commits still require a final deployment check.
- Real Storage upload tests remain outstanding: development buckets contain zero objects, so these code paths have not been exercised with actual binary uploads or two separately signed-in user sessions. Do not interpret SQL rollback tests or static syntax checks as end-to-end upload acceptance.
- These database policies and grants exist only in development project `kpprdsdurtsvdcwrlesi`. Production remains untouched; PR #1 remains draft and unmerged.


## Least-privilege review of unused UPDATE grants — 2026-12-03

- Read-only frontend search found no update operation against `move_booking_staff_assignments` or `move_provider_members`; current workflows only insert and read these records.
- The development database previously granted authenticated UPDATE on both tables. The assignment update policy's owner check did not constrain every relationship field, so leaving an unused write surface was unnecessary.
- Applied migration `20261203093138_revoke_unused_provider_membership_update_access`: revoked authenticated UPDATE and dropped the corresponding unused UPDATE policies on both tables. Existing INSERT/SELECT policies remain.
- Rechecked authenticated UPDATE grants across the public schema: only `move_disputes` and `move_payment_records` remain. Their UPDATE policies are admin-only.
- Rechecked anonymous table grants: only SELECT on the safe `available_properties` view remains.
- Development migration history now contains 71 versions; README updated.
- No production schema, grants or policies were touched.


## Latest integration preview and technical verification — 2026-12-03

- Latest integration head at this check: `477f729a3805d9f7687e093eaf6a6683586c6df5`.
- Cloudflare Pages check completed successfully for that exact commit. The integration branch preview remains `https://integration-profile-gateway.nyumbalink-kenya.pages.dev`.
- Latest preview retrieval returned HTTP 200 for both the homepage and `/move-me-home`; both contained their expected public content and KAA NAMI branding.
- Both inline JavaScript module bodies passed syntax compilation after stubbing the single external Supabase SDK import and supporting module-level await.
- Pull request #1 remains open, draft and unmerged. The PR contains 94 changed files, including 71 SQL migration files; the development database also reports 71 migration versions.
- Latest development security snapshot: 34/34 public base tables have RLS enabled; all five Storage buckets are private; no objects are stored in development Storage; only one anonymous table grant remains (SELECT on the safe `available_properties` view); only two authenticated UPDATE table grants remain (`move_disputes` and `move_payment_records`), each protected by admin-only UPDATE policy.
- All 24 public SECURITY DEFINER functions have an explicit empty search_path; none is executable by anon; 16 are executable by authenticated users and remain individually reviewed/guarded.
- Supabase Advisor reports two security warnings: leaked-password protection disabled and 16 authenticated-executable SECURITY DEFINER functions. It also reports 41 unused-index informational findings in the lightly populated development project; no index was removed on that basis.
- No new signed-in browser acceptance was completed. The interactive browser test timed out earlier; actual private Storage uploads, rendering, cross-account denial and signed-link expiry still require separate user-controlled Android testing with synthetic files and test accounts.
- No production database, website, payment provider, secrets or live customer data were touched. This remains a development preview, not a production release or launch approval.
