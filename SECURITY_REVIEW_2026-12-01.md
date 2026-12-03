# KAA NAMI integration branch — read-only Supabase security review

Date: 2026-12-01
Project inspected: `qumahqrtqdnupfqjxqyn` (NyumbaLink Kenya)
Scope: read-only schema, policies, function definitions, grants and Supabase Advisors. No database changes were made.

## Key findings

### Existing safeguards confirmed
- RLS is enabled on the inspected customer, property, contributor, payment and commission tables.
- Profile role changes are protected by the `protect_profile_role` trigger and `prevent_profile_role_change()`. A role change must use the authorised administrator function with transaction-local actor/target settings.
- The role-change function checks admin authority and blocks users from changing their own role. It currently refuses direct assignment of `landlord` and `contributor` roles until their application workflows are implemented.
- Contributor request claiming, available-request listing, claim history and lead submission all check the signed-in user and approved contributor application. The claim RPC enforces the maximum of three active requests and prevents a second active claim on the same request.
- House-lead SELECT policy exposes lead records only to the submitting contributor or an administrator. The renter does not have direct table access to landlord phone/name.
- Customer payment SELECT policy uses `customer_owns_service_payment(house_lead_id)` to scope payment rows to the renter who owns the linked house request.
- Admin payment verification checks administrator access and records provider, reference, verified timestamp and verifier. The commission trigger creates a 30% commission only after payment is marked paid and verified; on KSh 2,000 this is KSh 600.

### Important workflow gaps
1. `tenant_service_payments` currently grants authenticated users SELECT only. There is no customer-side insert/update permission or RPC to accept an introduction and submit an M-Pesa reference.
2. The payment row is created by a trigger when a house lead becomes `completed`. There is no customer-facing RPC that returns the property's safe, non-private details before payment.
3. There is no RPC that releases landlord name/phone only after payment is verified. The table's RLS currently prevents renters from reading `house_leads`, which is good; a secure, narrowly scoped release function is still needed.
4. No M-Pesa Paybill/Till number or Daraja payment gateway configuration was found in the inspected schema. Actual payment collection cannot be completed until the business payment channel is selected and configured securely.
5. Contributor application approval changes the application status, but does not set `profiles.role` to contributor. The claim functions use the approved application as the contributor authorisation check, so the contributor workflow can operate without a role change.
6. The landlord role exists in the profile role constraint, but the current role-change function explicitly blocks granting it and no landlord application/approval workflow was found. The landlord UI is therefore gated to already-authorised landlord accounts; a new verification workflow is needed before onboarding can be completed.
7. Estate-agent and investor are not database roles and have no configured workflows. Their current screens must remain interest-only/coming-soon.

## Supabase Advisor findings (2026-12-01)
- Security: 17 SECURITY DEFINER functions are executable by authenticated users. This is an advisory, not proof that all 17 are exploitable. Several inspected admin functions explicitly require `auth.uid()` and `is_admin()`; contributor RPCs check approved application ownership. All 17 must be reviewed individually before changing EXECUTE grants. Do not blanket-revoke them because the app relies on some authenticated RPCs.
- Security: 5 RLS-enabled tables have no policies: `platform_authority`, `platform_authority_audit`, `platform_owner`, `property_verifications`, and `private.platform_emergency_recovery`. The inspected table grants showed no anon/authenticated grants for the public platform tables, so this appears deny-by-default rather than a public exposure. Keep it that way unless a specific admin-only workflow requires access.
- Security: leaked-password protection is disabled in Supabase Auth. Recommend enabling it in Auth settings.
- Performance: 18 foreign keys are missing covering indexes; 14 policies have auth-function init-plan warnings; 3 tables have multiple permissive SELECT policies. These are performance advisories, not immediate proof of a data leak.
- The current role-protection trigger exists, and authenticated users have UPDATE grant on profiles; the trigger is an important safeguard and must be regression-tested before any policy or trigger change.

## Required next safeguards
- Add a landlord application and administrator approval process before enabling landlord dashboard submission for new accounts.
- Add a payment acceptance/reference workflow and two narrowly scoped customer RPCs: one to show non-private introduction details and one to reveal landlord contact only after verified payment.
- Ensure admin verification requires a customer-accepted introduction and a submitted payment reference.
- Review every SECURITY DEFINER function's body, search_path and EXECUTE grants individually; keep required customer/contributor RPCs available only to authenticated users.
- Enable leaked-password protection and rerun Supabase Advisors after approved changes.
- Add RLS tests for cross-customer access, unapproved contributors, role escalation, payment spoofing, and pre-payment landlord-contact access.

## Change status
No SQL, grants, RLS policies, functions, triggers, Auth settings, Storage settings, or live data were changed during this review.


## Current integration-branch controls
- The landlord application form and admin review queue depend on the proposed `landlord_applications` table and `admin_review_landlord_application` RPC.
- The payment and contact-release UI depends on the proposed payment RPCs in `database/proposals/landlord_and_payment_workflows.sql`.
- No proposed SQL has been applied to production.
