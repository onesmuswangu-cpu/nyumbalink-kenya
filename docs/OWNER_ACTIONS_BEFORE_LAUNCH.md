# KAA NAMI — owner actions required before launch

This checklist records the items that require the owner's account access, identity, money, legal authority or final decision. It is not a launch approval.

## 1. Business identity and public contact details

- [ ] Confirm the BRS-registered legal entity name and registration number.
- [ ] Confirm registered business address and official support phone/WhatsApp.
- [ ] Confirm the official support email. The current draft website footer uses `hello@nyumbalink.co.ke`, while WhatsApp Business uses `kaanami.kenya@gmail.com`; choose the contact that should be published.
- [ ] Decide whether to buy and configure a KAA NAMI domain and business email. No domain or workspace purchase has been made.
- [ ] Confirm the entity that will sign provider, processor and payment-provider agreements.

Evidence needed: BRS documents, confirmed support contact and domain/DNS access if purchased.

## 2. Kenyan legal and regulatory sign-off

- [ ] Obtain a written EARB/advocate opinion on whether paid rental introductions, contributor lead submissions and community house scouting amount to practising as an estate agent; confirm the required registration or registered-agent partnership.
- [ ] Confirm ODPC registration obligations for the rental/property and transport activities, and complete DPIA screening.
- [ ] Approve the privacy notice, data-processing purposes/lawful bases, sensitive property-data handling, retention schedule, data-subject request process and processor agreements.
- [ ] Confirm the production hosting region and cross-border transfer safeguards. The development Supabase project is in the EU and contains no production customer data. For sensitive-data transfers, obtain the required explicit consent and appropriate safeguards.
- [ ] Ask counsel to confirm whether a monetary threshold has been prescribed for Consumer Protection Act section 17(4) and (6), and which internet/remote agreement provisions apply to KAA NAMI's fee and moving quotations.
- [ ] Obtain Kenyan consumer-protection, tax, invoicing and company-law review.
- [ ] Have a Kenyan insurance broker/lawyer approve goods-in-transit, motor, provider, worker and platform-liability requirements and the uninsured-provider disclosure.

Evidence needed: written legal opinions, ODPC registration/confirmation, approved terms/privacy notice, insurance advice and signed policies. Do not publish the legal drafts until approved.

## 3. Payment provider and money handling

- [ ] Select a CBK-authorised payment provider.
- [ ] Obtain written confirmation that the provider supports KAA NAMI's marketplace collection, provider settlement, reconciliation, refunds and compensation model.
- [ ] Open/confirm the correct business collection and settlement accounts.
- [ ] Configure signed server-side payment callbacks/webhooks, idempotency, reconciliation and refund/payout references.
- [ ] Test live collection, settlement, refund and provider payout with the provider before accepting customers.

No live payment credentials, Paybill/Till, webhook secret, actual payment, refund or payout has been configured or performed. Do not collect customer money until the legal/payment arrangement is approved.

## 4. Supabase Auth and browser acceptance

- [ ] In the development Supabase Auth settings, enable leaked-password protection if the project plan supports it.
- [ ] Add the exact integration-preview origin to Auth Redirect URLs and confirm the Site URL. Add the approved production origin separately before production.
- [ ] Test password reset email delivery, token exchange and password update using an account/mailbox you control.
- [ ] Create or nominate separate test accounts for renter, contributor, landlord, estate agent, investor, individual provider, company provider and admin.
- [ ] Sign in on Android and test each dashboard, notifications, form validation, uploads, signed media/document access, cross-account access and logout.
- [ ] Review the final mobile pages and all public contact/legal links.

The public preview and database tests are not a substitute for this signed-in browser acceptance. No user password or OTP should be shared with ChatGPT.

## 5. Final release approval

- [ ] Review the final readiness report and any unresolved warnings.
- [ ] Explicitly approve merging the draft integration PR.
- [ ] Explicitly approve production Supabase/hosting changes and public launch.
- [ ] Confirm the launch date and customer-support coverage.

## Current safety status

- Integration branch and preview only.
- Production website and production Supabase have not been changed.
- Draft PR #1 remains open and unmerged.
- Live payments, refunds and payouts remain disabled.
- No public launch has occurred.
