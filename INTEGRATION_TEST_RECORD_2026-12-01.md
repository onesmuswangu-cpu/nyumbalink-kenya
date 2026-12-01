# Integration branch test record

Date: 2026-12-01
Branch: `integration/profile-gateway-2026-12-01`
Draft PR: https://github.com/onesmuswangu-cpu/nyumbalink-kenya/pull/1

## Static checks completed
- Fetched the current `index.html` from the integration branch.
- Extracted the inline JavaScript module and performed syntax compilation in an async wrapper after removing the top-level import line for syntax-only validation.
- JavaScript syntax check: PASS.
- Required source markers: PASS for all 22 checks covering five profile cards, renter dashboard, contributor application/claim/lead RPCs, landlord application, tenant verified-introduction/payment/contact RPCs, admin lead/application/payment review, and retained production sections.
- Production sections retained: homes, requests, property posting and admin.
- Payment channel gate remains `PAYMENT_CHANNEL_CONFIGURED=false`.

## Security workflow checks by source inspection
- Profile selection is stored in user metadata only and is not used as an authorization claim.
- Contributor request claim and lead submission call existing RPCs that enforce application approval, ownership and the three-active-request limit server-side.
- Renter introduction display uses a proposed RPC that returns no landlord name/phone.
- Landlord contact release calls a proposed RPC only after paid status and a non-null verified timestamp.
- Admin payment verification checks the submitted provider/reference and requires accepted payment state in the proposed SQL.
- Proposed SQL cancels pending/processing payments if a previously verified lead becomes unavailable before payment verification; any funds already received in that edge case require a manual refund until refund automation exists.
- Commission creation remains tied to the existing paid-and-verified trigger (30% = KSh 600).

## Not tested yet
- Browser rendering on Android or desktop.
- Supabase Auth signup/login and email confirmation.
- Real contributor application, claim, lead submission, landlord approval, payment reference or contact-release RPC execution.
- Storage uploads and property listing approval.
- Cross-account RLS tests and the proposed SQL execution.
- Safaricom M-Pesa collection/refund.

## Why end-to-end tests are blocked
- No Supabase development branch exists yet. Creating one costs **US$0.01344 per hour** while active. User approval of this recurring cost is required before creating it.
- No official KAA NAMI Paybill/Till or Daraja STK Push configuration has been supplied/confirmed. The payment UI is therefore deliberately disabled.
- The current live Netlify site is not connected to this branch. No preview or deployment was made.

## Safety status
- GitHub `main`: unchanged.
- Production baseline branch: unchanged.
- Supabase production schema/data/settings: unchanged.
- Netlify production site: unchanged.
- Draft PR only; not merged or deployed.
