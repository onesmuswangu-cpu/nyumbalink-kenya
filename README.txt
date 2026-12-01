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
