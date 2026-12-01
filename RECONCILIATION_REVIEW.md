# Production vs Five-Profile Review

Date: 2026-12-01

## Scope
Read-only comparison of:
- Live production baseline: `netlify-production-baseline-2026-12-01`
- Five-profile review: `main`
- Password-recovery experiment: `feature/password-recovery`

No deployment, Netlify connection, Supabase change, or production change was made.

## Findings

### 1. Keep the production baseline as the foundation
The production baseline contains the current nationwide rental site and its existing workflows:
- 47-county search and property submission
- Town and neighbourhood fields
- Maximum-rent filtering
- Approved-listing display and admin approval flow
- Up to five property photos using `property-media` and `photo_urls`
- House-request form and existing Supabase integration
- Current production affordability wording and genuine-photo placeholder

Do not replace the production file wholesale with `main/index.html`. The review branch is an older review copy and would roll back some live-site content and formatting.

### 2. Five-profile gateway: reusable, but incomplete for the agreed product
The `main` branch adds five choices:
- Renter / Tenant
- House-finding Contributor
- Landlord / Property Owner
- Estate Agent
- Investor

Selecting a card opens the existing sign-up form and stores `intended_profile` and `intended_profile_label` in Supabase Auth user metadata. The screen explicitly says selection does not grant database permissions. Existing role checks and contributor approval remain authoritative.

Important gap: the five choices do NOT each open a distinct role-specific dashboard. They lead to sign-up; the metadata records intent only. Estate-agent and investor functions are explicitly described as not yet configured. Contributor selection does not submit a contributor application or activate contributor access.

Recommendation: transplant only the gateway UI/CSS and safe profile-intent handling into a new integration branch based on this production baseline, then implement and test role-appropriate destinations separately. Never derive permissions from profile metadata.

### 3. Password recovery: do not merge yet
The `feature/password-recovery` branch adds a forgot-password link, reset form, and Supabase password update call. However, its reset email redirects to:
`https://kaanamipasswordrecoveryupdate-githii1.vercel.app/?password-recovery=1`

That Vercel URL was previously observed to show a protected deployment/login screen rather than the reset page. The reset destination must be made publicly reachable, configured in Supabase's allowed redirect URLs, and end-to-end tested before this feature is considered safe to include.

### 4. Other implementation differences to preserve/review
- Production has the current live nationwide copy and footer; retain it.
- Production baseline does not contain the hardcoded hidden property ID found in `main`; do not reintroduce that exclusion.
- The password-recovery branch includes cleanup of uploaded Storage objects if a property insert fails. Production currently lacks this cleanup. This is a useful candidate improvement, but it should be tested for Storage permissions and failure paths before transplanting.
- Neither profile branch contains the agreed KSh 2,000 tenant payment journey or contributor request-claiming interface. These need a separate frontend integration against the existing backend; do not invent new tables or permissions during this UI merge.
- These branches still use NyumbaLink branding, not KAA NAMI.

## Recommended merge sequence
1. Keep `netlify-production-baseline-2026-12-01` unchanged as the preserved source baseline.
2. Create a separate integration branch from it.
3. Port only the five-profile gateway UI and profile-intent metadata logic from `main`, retaining all production nationwide search/listing/forms/admin code.
4. Make profile choices route to the actual configured experience. For unconfigured estate-agent/investor features, show a clear interest/coming-soon route rather than implying a working dashboard.
5. Keep role permissions controlled by existing database roles, RLS and approval checks; profile metadata must never grant access.
6. Treat password recovery as a separate fix until its redirect destination is reachable and tested.
7. Separately integrate and test the contributor claim and KSh 2,000 payment journey against existing Supabase objects.
8. Test mobile and desktop flows and database interactions before asking for any Netlify connection or deployment approval.

## Safety status
- Live Netlify site: unchanged
- GitHub `main`: unchanged
- Supabase: unchanged
- Netlify repository connection: not made
- Deployment: not performed
