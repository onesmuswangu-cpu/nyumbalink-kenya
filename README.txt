NyumbaLink Kenya — Five-profile entry screen review build

STATUS: REVIEW COPY ONLY. This package has not been deployed. The live Netlify production site remains unchanged.

WHAT CHANGED
- Replaces the old opening hero with a profile-selection welcome screen.
- Adds five entry choices: Renter / Tenant; House-finding Contributor; Landlord / Property Owner; Estate Agent; Investor.
- Selecting a profile opens the existing Supabase sign-up form and records the selected intent in Supabase Auth user metadata (intended_profile and intended_profile_label).
- The login flow remains the existing Supabase email/password login.
- Existing property search, county/town/budget filters, property submissions, house-request form, admin dashboard and existing database integration are retained.

SECURITY / BACKEND BOUNDARIES
- No SQL migration is included or required for this UI-only change.
- No database tables, RLS policies, grants, functions, roles, or storage policies were changed.
- Profile selection is user metadata only and MUST NOT be treated as proof of role or permission. It does not grant contributor, landlord, estate-agent, investor, or admin access.
- Existing database role checks and approval workflows remain authoritative.
- Estate-agent and investor profiles are interest/intent choices only; dedicated roles, dashboards, and investment workflows are not implemented by this change.
- Contributor access still requires the existing application and approval process; this screen does not submit an application.

TESTING
- Check the five profile cards on mobile and desktop.
- Verify each card opens sign-up with the correct profile explanation.
- Verify switching between sign-up and login retains the selected profile context.
- Verify login still works for existing accounts and does not change their database role.
- Verify existing property search, property submission, house-request submission and admin access continue to work.

DEPLOYMENT
Do not publish this package until the user has reviewed and approved it and the production deployment pause is explicitly lifted.
Preview deployment trigger — no website changes.
