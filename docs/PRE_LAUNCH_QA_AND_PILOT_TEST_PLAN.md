# KAA NAMI pre-launch QA and pilot test plan

Updated: 2026-12-01
Target: development / integration branch only
Release status: NOT READY FOR PUBLIC LAUNCH

## Test rules
- Use synthetic test accounts and fictional data only.
- Never upload a real National ID, bank account, exact home address, or private landlord contact during preview testing.
- Never enter real M-Pesa payment references or transfer money in preview.
- Do not test by editing production records.
- Record the browser/device, account role, steps, expected result, actual result, evidence and defect reference for every test.
- A green static syntax check is not a browser end-to-end pass.

## A. Rental marketplace role and access tests
- [ ] New customer signup creates only a customer profile.
- [ ] Selecting Contributor, Landlord, Estate Agent or Investor in the UI does not grant the corresponding database role.
- [ ] Contributor application is private to applicant/admin; status begins pending.
- [ ] Pending/rejected contributor cannot claim requests or submit leads.
- [ ] Approved contributor can claim no more than three active requests; concurrent fourth claim is rejected server-side.
- [ ] Contributor can release only their own unsubmitted claim.
- [ ] Contributor cannot submit a lead without confirming owner/authorised representative permission.
- [ ] Contributor cannot view another contributor's private claims or leads.
- [ ] Landlord application requires review; approval changes role only through guarded admin workflow.
- [ ] Landlord sees only own listings/submissions.
- [ ] Estate Agent and Investor interest screens do not expose privileged data or grant roles.
- [ ] Admin review actions reject non-admin users.
- [ ] Public property search shows approved listings only; pending/rejected listings remain private.
- [ ] Tenant request is free; tenant sees only safe property details before verified service payment.
- [ ] Landlord private contact is released only after payment verification and accepted introduction.
- [ ] Temporary support number is replaced with official business contact before public launch.

## B. Move Me Home customer tests
- [ ] Customer can create standard and urgent requests without exposing exact pickup/destination addresses publicly.
- [ ] Customer can upload optional request photos to private storage; file type/size limits are enforced.
- [ ] Customer can see only own requests, quotes and bookings.
- [ ] Customer can compare eligible provider quotations, rating summary and insurance disclosure.
- [ ] Customer can accept one quote only; competing quote acceptance cannot create duplicate bookings.
- [ ] Customer can read/send chat messages only for their own booking.
- [ ] Customer can see booking status events only for their own booking.
- [ ] Customer can upload damage/missing-item evidence and open a dispute.
- [ ] Customer can confirm completion only for own eligible booking.
- [ ] Customer can submit one permitted review per review target/booking.
- [ ] Customer can report a review without editing another user's review.

## C. Move Me Home provider tests
- [ ] Individual and company applications begin pending.
- [ ] Provider ID and business/vehicle/insurance documents are private; never publicly accessible.
- [ ] Unverified provider cannot submit an eligible quote or accept work.
- [ ] Provider cannot change their own verification status or insurance badge.
- [ ] Provider sees only own quotes, bookings, earnings and payout history.
- [ ] Provider can quote only a request they are eligible to serve.
- [ ] Server calculates 20% platform commission and 80% provider share; client-supplied split is ignored.
- [ ] Provider cannot change an accepted quote or booking amount outside the guarded workflow.
- [ ] Company owner can add pending staff and vehicles but cannot self-verify them.
- [ ] Only verified staff/vehicles can be assigned where required.
- [ ] Provider can add before/after evidence only to an assigned booking.
- [ ] Provider cannot confirm tenant completion on the tenant's behalf.
- [ ] Provider can review customer only after a genuine completed booking.

## D. Payments, refunds and payout tests (sandbox only)
- [ ] Payment reference submission does not mark payment paid.
- [ ] Only an authorised admin/payment callback path can mark a payment verified.
- [ ] Duplicate callback/reference does not create duplicate payment or payout records.
- [ ] Unpaid booking cannot become payout-ready.
- [ ] Tenant confirmation plus paid status creates exactly one ready payout record.
- [ ] Open/under-review/refund-required dispute prevents payout record creation or keeps payout held.
- [ ] Resolved dispute follows recorded admin decision and audit trail.
- [ ] Commission is exactly 20% and provider share 80%, with rounding rules documented.
- [ ] Customer cancellation before provider departure triggers full refund workflow.
- [ ] Provider cancellation triggers full refund workflow.
- [ ] Customer cancellation after departure uses only a pre-disclosed, approved and evidenced travel-cost deduction.
- [ ] Refund/reversal reconciliation is tested before payout integration is enabled.
- [ ] Real M-Pesa/bank payout is not enabled until authorised PSP, settlement and payout controls are signed off.

## E. Storage, privacy and security tests
- [ ] Anonymous users cannot read any Move Me Home private table or private bucket object.
- [ ] Customer A cannot read Customer B's request addresses, photos, messages, evidence or payments.
- [ ] Provider A cannot read Provider B's private verification documents, payout preferences or bookings.
- [ ] Non-admin cannot read National ID, business documents, exact addresses or private evidence without booking-specific permission.
- [ ] Signed URLs are short-lived and cannot be reused after expiry.
- [ ] Upload rejects disallowed file types and oversized files.
- [ ] Authenticated SECURITY DEFINER RPCs are individually reviewed for explicit caller/ownership/admin checks.
- [ ] Enable leaked-password protection in Supabase Auth before public launch.
- [ ] Review all RLS-disabled/no-policy warnings; confirm RPC-only tables have direct grants revoked intentionally.
- [ ] Confirm backup, incident response, account recovery, admin MFA and staff access review.

## F. Mobile/browser compatibility
- [ ] Android Chrome: signup, login, password reset, role dashboard and logout.
- [ ] Android Chrome: customer rental request and property search.
- [ ] Android Chrome: contributor application, claims and lead submission.
- [ ] Android Chrome: Move Me Home request, provider application and quotation comparison.
- [ ] Android Chrome: private uploads, chat, status tracking, evidence and reviews.
- [ ] Desktop browser: admin review queues and dispute workflow.
- [ ] Test slow/mobile network, interrupted upload, refresh during submission, expired session and back navigation.
- [ ] No horizontal overflow, clipped controls, inaccessible labels or unhandled errors.

## G. Operational and legal launch gates
- [ ] Kenyan advocate's written opinion on EARB obligations and contributor/scout activity.
- [ ] ODPC registration status, DPIA screening, privacy notice, data retention/deletion schedule and cross-border safeguards.
- [ ] Written legal/payment-provider confirmation for marketplace collection and provider settlement.
- [ ] CBK-authorised PSP contract supports collection, split/delayed settlement, refunds and payout reconciliation.
- [ ] Insurance broker confirms acceptable goods-in-transit cover and evidence-check process.
- [ ] Company registration, permits, KRA/tax and commission invoicing reviewed.
- [ ] Customer terms, provider agreement, privacy notice, cancellation/refund and complaints procedures signed off.
- [ ] Official business phone, email, payment channels and support coverage ready.
- [ ] Provider vetting and escalation SOPs trained with named staff.
- [ ] Incident response, fraud, damage claims and customer complaint drills completed.

## H. Pilot acceptance criteria
- At least one successful synthetic end-to-end rental journey for each permitted role.
- At least one successful synthetic Move Me Home journey from request through quote, booking, evidence, tenant confirmation, payout record and review.
- Negative tests prove cross-account privacy and role restrictions.
- Payment and payout tests run only in sandbox with no real funds.
- No unresolved critical/high security or data-integrity defects.
- All legal/payment/insurance gates have written sign-off.
- User reviews final preview and explicitly authorises production release.

## Current verified facts
- Development Supabase project is separate from production.
- 23 Move Me Home tables have RLS enabled.
- No anonymous SELECT privilege was found on Move Me Home tables.
- Three Move Me Home storage buckets are private.
- Quote-acceptance and company-owner RLS simulations were previously reported as passing in rolled-back tests.
- Database-level rollback tests passed for pre-departure full refunds, post-departure evidenced travel-cost deductions, refund queueing, provider compensation records, refund-required disputes and provider-favour dispute resolution. Real browser workflows and payment-provider transfers remain outstanding.
- Full signed-in mobile browser testing remains outstanding. Database-level rollback tests passed for quote acceptance, verified-payment state transitions, completion evidence, customer confirmation, payout-record creation and admin payout-state synchronization. Live payment callbacks, actual settlement and provider transfers remain untested.
- Current Supabase Security Advisor checks report 16 authenticated-executable SECURITY DEFINER warnings across the application and leaked-password protection disabled. These warnings were individually reviewed; anon EXECUTE is denied and the functions enforce fixed empty search paths plus caller/ownership/admin checks as appropriate. The admin property-review RPC uses SECURITY INVOKER with admin/owner RLS; tenant_service_payments has an admin-only read policy.
- No live payment or payout integration is configured.
- GitHub PR #1 remains draft/unmerged; production must remain untouched.


## Community house-scout listing tests
- Only a signed-in contributor with an approved contributor application can submit a community listing.
- A contributor can submit in any Kenyan county/town, regardless of their profile coverage areas.
- Daily cap: first 5 submissions in the Africa/Nairobi calendar day accepted; sixth rejected. Verify concurrent submissions cannot exceed 5.
- No cap on the contributor's number of approved active listings.
- Each submitted listing requires 5–10 genuine image uploads; 4 or 11 must be rejected.
- Optional walkthrough video accepts only MP4/MOV/WebM up to 50 MB; invalid MIME/oversize files rejected.
- Verify storage object ownership; fake paths, another user's object paths or missing uploads are rejected.
- Owner/authorised representative name, phone and permission method are stored only in property_private_contacts. Anonymous users must never read this table.
- Owner/landlord listing form requires explicit owner/authorised representative permission confirmation.
- Public anonymous role cannot SELECT the public.properties base table or retrieve submitted_by/permission_confirmed/private contact details; column-level grants expose only safe fields, and the security-invoker public.available_properties view returns approved/unexpired listings only.
- Pending property photos/videos are not accessible to anonymous users. Approved, unexpired listing media can be obtained only through signed URLs. Expired listing media cannot be signed for public use.
- Admin approval of a community listing must fail if permission confirmation, private contact, availability date or 5–10 photos are missing.
- On approval, expiry is set to 7 days; public search hides expired records; reconfirmation requires active contributor approval and renewed availability/permission confirmation.
- Duplicate review flags similar county/town/property-type/rent records and shows timestamps; admin compares evidence and does not auto-reject.
- Direct estate-agent source submissions remain blocked until EARB registration workflow is verified.
- Storage uploads, signed URL behaviour and daily-cap concurrency require browser/API tests before launch.


## Move Me Home provider-document tests
- Individual provider and company owner National ID files must exist in the private provider bucket and belong to the account owner.
- Company applications without a valid company registration document are rejected.
- Every company team member requires an ID document; a team member with role driver must also provide a valid driving licence.
- Every vehicle must have a valid logbook or owner-authority document owned by the provider account.
- Provider cannot be marked insured without an uploaded insurance document and an unexpired insurance expiry date; uninsured providers remain accepted and must be clearly labelled.
- A provider offering transport or full-service work cannot be activated or quote until at least one vehicle is verified.
- Quotes for transport/full-service requests are rejected if no verified vehicle exists; booking creation rechecks eligibility.
- Admin verification must fail if required document paths are missing, owned by another account or absent from private storage.
- Provider hardening script: database/reference/MOVE_PROVIDER_VERIFICATION_HARDENING.sql. Browser tests with real test uploads remain outstanding.


## QA status reconciliation — 2026-12-02

- The database-level Move Me Home cancellation/refund/compensation, dispute-resolution, completion/payout and review-moderation rollback tests described in the development audit have since passed. This updates earlier checklist wording that still described those database workflows as outstanding. Browser/mobile acceptance, real payment-provider callbacks, actual refunds and payouts remain open.
- The current Supabase Security Advisor count is 16 authenticated-executable SECURITY DEFINER warnings, not the earlier 14-function count recorded in the original checklist. These remain documented warnings; leaked-password protection is still disabled.
- No real customer funds, refunds or provider payouts were used in QA. All synthetic workflow rows were rolled back.
