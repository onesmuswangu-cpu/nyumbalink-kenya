# Account dashboard implementation status

Branch: `integration/profile-gateway-2026-12-01`
Built from: `netlify-production-baseline-2026-12-01`

## Implemented in this branch
- Five-profile gateway preserved.
- Authenticated renter dashboard shows the customer's own house requests and links to existing search/request sections.
- Contributor onboarding form inserts a pending application under the signed-in user's ID.
- Approved contributors can load available requests, claim requests, see their own claims, release an unsubmitted claim and submit a house lead through the existing RPCs.
- The server remains authoritative for contributor approval, ownership, the three-active-request cap and permission confirmation.
- Landlord application form is available for customer accounts; approval through the proposed backend workflow assigns the database role. The landlord dashboard is displayed only when the verified database profile role is `landlord` and lists the user's own submissions.
- Estate-agent and investor selections show distinct coming-soon/interest-only screens. They do not grant roles or access.
- Renter screen shows safe details from verified introductions and calls the proposed contact-release RPC only after paid/verified status. Acceptance and M-Pesa reference submission are wired but gated off until the official payment destination is configured.
- Admin queues now include property reviews, customer requests, contributor applications, house-lead verification/rejection, landlord applications and tenant service-payment verification.
- Existing nationwide homepage, property search, listings, photo uploads, house request form and admin area are retained.

## Not yet complete
- The landlord verification/application workflow is coded in the branch but depends on the proposed SQL objects; it is not live until tested and applied to a development database.
- Actual online payment initiation is not active. The proposed SQL adds verified-introduction display, tenant acceptance/reference submission and secure landlord-contact release; the frontend payment gate remains false until the SQL is tested and the official payment destination is configured.
- Separate estate-agent and investor systems; these are intentionally not enabled.
- Password recovery remains deferred until the redirect destination is publicly reachable and tested.

## Static checks performed
- Inline module JavaScript syntax parsed successfully after removing its top-level import statement for syntax-only compilation.
- All five profile card identifiers present.
- Dashboard container and routing code present.
- Contributor RPC names and application table references present.
- Existing production sections for homes, requests, property posting and admin retained.
- No database calls were executed that mutate data; no Netlify deployment or connection was made.

## Browser test limitations
The integration branch is not connected to a preview host. Therefore no real browser, Auth email, Storage upload, live RPC or mobile/desktop end-to-end test has yet been completed. The static checks do not replace those tests.


## Latest static verification
The current integration HTML was re-fetched from GitHub and its inline module JavaScript passed V8 syntax compilation after removing the module import for syntax-only checking. Required profile, dashboard, contributor, landlord, payment-gate and admin-review markers were all present. The one repeated `switchMode` ID is generated dynamically when the authentication modal switches between login/signup; it is not duplicated in the static DOM at the same time.

No live browser or end-to-end test has been performed.
