# Account dashboard implementation status

Branch: `integration/profile-gateway-2026-12-01`
Built from: `netlify-production-baseline-2026-12-01`

## Implemented in this branch
- Five-profile gateway preserved.
- Authenticated renter dashboard shows the customer's own house requests and links to existing search/request sections.
- Contributor onboarding form inserts a pending application under the signed-in user's ID.
- Approved contributors can load available requests, claim requests, see their own claims, release an unsubmitted claim and submit a house lead through the existing RPCs.
- The server remains authoritative for contributor approval, ownership, the three-active-request cap and permission confirmation.
- Landlord dashboard is displayed only when the database profile role is already `landlord`; it lists the user's own submissions and links to the existing property form.
- Estate-agent and investor selections show distinct coming-soon/interest-only screens. They do not grant roles or access.
- Renter screen explains the KSh 2,000 fee policy and warns against unverified payment instructions; it does not pretend online payment/contact release is ready.
- Existing nationwide homepage, property search, listings, photo uploads, house request form and admin area are retained.

## Not yet complete
- New landlord verification/application workflow. The current backend blocks granting the landlord role through its role-change function.
- Actual online payment initiation is not active. The proposed SQL adds tenant acceptance/reference submission and secure landlord-contact release; the frontend payment gate remains false until the SQL is tested and the official payment destination is configured.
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
