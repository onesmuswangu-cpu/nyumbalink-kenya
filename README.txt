NYUMBALINK KENYA — LIVE PRODUCTION BASELINE
Captured: 2026-12-01
Source Netlify site: https://bespoke-pastelito-5c2898.netlify.app/
Source production deploy ID: 6b08be7ba2aecf78dec41e44

This branch preserves the HTML currently served by the live Netlify production site as a separate baseline. It was created from main and the root index.html was replaced with the live production HTML captured directly from the public deployment.

Verified live-site characteristics:
- Nationwide rental/property search with 47-county selection
- Town and neighbourhood fields
- Monthly rent budget filtering ("Homes within my budget")
- Property photo upload support using the property-media storage bucket and photo_urls field
- New property submissions require approval before public display
- Genuine-property-photo placeholder when a verified photo is not supplied

Not present in this production snapshot:
- Five-profile gateway
- KAA NAMI branding (the live site still uses NyumbaLink)
- KSh 2,000 tenant service-fee/payment journey
- Contributor request-claiming interface

Important safety notes:
- This is a source backup/reconciliation branch only. It is not connected to Netlify and has not been deployed.
- The main branch and the live Netlify production site were not changed.
- No Supabase schema, RLS, grants, policies, functions, storage settings, or data were changed.
- Do not connect this branch to production until the frontend/backend differences are reviewed and the user explicitly approves.
- The original live deployment ZIP backup should also be retained separately.


## Integration branch: five-profile gateway
Branch: `integration/profile-gateway-2026-12-01`
Created from the preserved live production baseline `netlify-production-baseline-2026-12-01`.

This branch adds the five-profile welcome gateway (renter, contributor, landlord/property owner, estate agent, investor) ahead of the existing production homepage. It preserves the nationwide production homepage, search, listing, property photo, request, and admin code.

Profile selection is stored only as Supabase Auth user metadata (`intended_profile` and `intended_profile_label`). It does not assign a database role, approve an application, or grant permissions. Contributor access remains subject to the existing approval process. Estate-agent and investor workflows are not configured and are presented as interest-only selections.

The selected profile is displayed during signup. Existing login and signup behavior is retained. No new dashboard routing has been implemented; this branch is a gateway integration for review/testing, not a claim that five separate dashboards are complete.

No Supabase schema, RLS, grants, policies, functions, storage settings, or data were changed. No Netlify connection or deployment was made. Do not connect/deploy until review and explicit approval.
