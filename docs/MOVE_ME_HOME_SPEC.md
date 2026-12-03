# KAA NAMI — Move Me Home
## Product and launch specification

Status: approved product direction; development only. This document is not a public service promise or a production deployment.

## Purpose
A nationwide Kenyan moving-services marketplace. It is open to anyone moving house, including people who found their home outside KAA NAMI.

## Customer services
- Transport: pickup, van and lorry.
- Manpower: loading, unloading and carrying.
- Packing and unpacking.
- Full-service moving.

## Provider model
- Free registration; no subscription or joining fee.
- Both independent individuals and registered companies/teams may apply.
- Providers submit a National ID for identity verification. Store ID files in private storage with least-privilege access; never expose ID images or ID numbers to customers or other providers.
- Transport providers supply relevant vehicle and operating documents.
- Companies supply business details and authorised team/member information.
- Provider states whether valid goods-in-transit insurance is held. Insured status must be evidenced; uninsured status must be clearly disclosed.
- Provider states service areas, service categories, team capacity and availability.
- Provider statuses: pending, verified, rejected, suspended. Only verified providers can quote or accept work.
- A company account may manage multiple verified vehicles and workers through its owner account; each driver must have a driving-licence document. Companies may assign verified staff to active jobs. Independent providers manage their own jobs.

## Customer booking flow
1. Customer chooses service category/categories.
2. Customer enters pickup and destination, moving date/time, standard or urgent timing, belongings, approximate item count, floors/lift access, manpower needs and optional photos/instructions.
3. Customer submits a request.
4. Eligible verified providers submit custom quotations. Do not show a fabricated estimator. An estimator may be introduced only after sufficient, validated local market data exists.
5. Customer compares total price, itemised services, provider rating, provider type, insurance status and availability.
6. Customer selects a quotation and pays KAA NAMI through an approved, tested payment channel.
7. Booking chat is available to the customer and selected provider. Personal phone numbers remain private in the app; calls may be arranged when necessary without publicly exposing private contact details.
8. Booking progress is recorded: booking received, provider selected, payment confirmed, provider on the way, moving in progress, move completed, provider payout released.
9. Provider uploads before-loading and after-unloading evidence.
10. Customer confirms completion or reports a problem.
11. If the customer does not respond within 24 hours, KAA NAMI contacts the customer and performs a manual review. Silence alone is not acceptance.
12. Once completion and payment are verified, and no unresolved dispute exists, KAA NAMI initiates provider payout immediately.

## Pricing and commission
- Providers quote their own prices. Any indicative price range is disabled until based on real, sufficiently sampled local data.
- The customer sees and accepts the full price before paying.
- KAA NAMI's commission is 20% of the completed moving job price.
- Provider receives 80%, subject to disclosed payment-processing fees if any are later introduced. Do not silently deduct fees.
- Illustrative example only: KSh 5,000 total; KAA NAMI KSh 1,000; provider KSh 4,000.
- Provider payouts may use M-Pesa or bank transfer after payment rails and secure payout verification are configured.
- Immediate payout means initiation immediately after verified tenant completion and cleared customer payment; actual bank/M-Pesa delivery may be subject to network/provider processing times.
- Hold payment during a genuine unresolved dispute. Do not automatically release funds because the customer is silent.

## Cancellations, refunds and disputes
- Provider cancellation: full customer refund.
- Customer cancellation before provider departs: full refund.
- Customer cancellation after provider starts travel: any deduction must be limited to a previously disclosed, customer-approved and evidenced travel cost.
- Provider non-completion: hold payment and investigate.
- Damage/loss: record evidence, investigate, apply published liability terms and any valid insurance.
- Insured providers must supply evidence of current cover. Uninsured providers must be clearly labelled. KAA NAMI must not imply insurance exists where it does not.
- Define refund and dispute response timeframes before launch and have Kenyan legal review of consumer, insurance and payment obligations.

## Reviews
- Two-way reviews only for genuine completed bookings. Public provider rating summaries are derived from visible reviews; participants can report reviews for moderation.
- Customer may rate provider on punctuality, care of belongings, professionalism, value and overall experience.
- Provider may rate customer on communication, accuracy of booking information, cooperation and conduct.
- Both parties may report abusive or inaccurate reviews; moderation requires evidence and an audit trail. Providers cannot pay to remove negative reviews.

## Privacy, security and evidence
- Booking chat is restricted to the customer and provider on that booking, plus authorised support/admin staff for dispute handling. Live updates use Supabase Realtime where enabled.
- Before/after photos and other evidence are private to booking participants and authorised reviewers.
- ID, business, vehicle and insurance documents use private storage, not public URLs.
- Collect only necessary identity data. Prefer storing private document paths and verification outcomes rather than raw ID numbers. Establish retention/deletion rules and audit access.
- GPS tracking is optional future scope; do not silently collect or expose live location in the first release.
- Enforce RLS for every exposed table and private storage bucket. Company staff records, assignments, verification documents and payout details are restricted to the company owner and authorised KAA NAMI reviewers. Do not trust frontend role selections or user-editable metadata for permissions.

## Launch gates
- Production remains untouched until separate final launch approval.
- No real payment collection or payout until a licensed/approved payment provider, business settlement account, webhook/signature verification, reconciliation, refunds and payout controls are configured and tested.
- No public rollout until Kenyan legal review covers data protection, identity-document handling, consumer protection, insurance disclosure/liability, tax and payment-provider obligations.
- Run end-to-end tests for customer, individual provider, company manager, team member and admin/support roles; test cross-account isolation, RLS, storage access, cancellation, refund, dispute, payment replay and duplicate payout prevention.
- Add monitoring, audit logs, support escalation and operational procedures before launch.


## Launch compliance gates
- The rental marketplace and paid scout/contributor model must be reviewed against the Estate Agents Act and EARB registration requirements. Contributor naming does not itself create an exemption.
- Provider payment collection and 80% remittance must use an appropriately authorised payment provider and receive legal confirmation under the National Payment System Act before live money is processed.
- Data protection registration, ID-document minimisation/retention, privacy notices and cross-border hosting safeguards must be reviewed before collecting real identity documents or customer addresses.
- The Consumer Protection Act online/remote agreement disclosure, cancellation and copy-of-agreement requirements must be built into the final booking flow.
- No production payments, public launch or real ID uploads until written legal and operational sign-off.


## Cancellation, refund and travel-cost compensation
- Customer and assigned provider can request cancellation while a booking is awaiting payment, confirmed, provider-en-route or in progress, subject to payment-verification state.
- KAA NAMI admin reviews every cancellation request; the platform does not auto-cancel or auto-refund.
- Provider cancellation and customer cancellation before provider departure result in a full refund record when payment was collected.
- If a customer cancels after the provider has departed, an admin may deduct only an agreed, evidenced travel cost. A provider travel-cost receipt is mandatory before a deduction greater than zero is accepted.
- The deducted amount is recorded as separate provider travel-cost compensation; the normal 20% completed-job commission does not apply to a cancelled job.
- Refunds and travel-cost compensation are recorded with status and external transaction reference. The preview does not send money; an authorised payment provider and manual/sandbox reconciliation are still required.
- A cancellation request is not complete until the admin decision and any refund/compensation records are reconciled.
- A booking that is disputed or cancelled remains payout-held; silence or a pending cancellation does not release provider earnings.
