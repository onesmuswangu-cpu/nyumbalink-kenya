# Supabase migration history

The `supabase/migrations/` directory contains the ordered SQL migration source reconstructed from the isolated development project's `supabase_migrations.schema_migrations` history on 2 December 2026.

- There are 72 recorded migration versions in the development project (66 reconstructed baseline/workflow migrations plus five December 3, 2026 cleanup/security-hardening migrations).
- The one-time development administrator bootstrap at version `20261201091812` was **not** copied as an executable one-time promotion. Its portable `prevent_profile_role_change()` guard definition is preserved in `20261201091812_first_admin_role_change_guard.sql`.
- Use `supabase/manual/dev_first_admin_bootstrap.sql` only when preparing a separate, empty development project and after creating and confirming the intended first Auth user.
- The December 3, 2026 migrations add a DELETE policy and matching table privilege for a customer to remove exact pickup/destination details only from their own cancelled request when no booking exists. They also allow an owner to remove only their own pending Move Me Home provider profile; operational foreign-key references prevent deletion after quotes, bookings, reviews or payouts exist. A follow-up migration removes recursive policy subqueries discovered during rollback QA. The failed-submission cleanup path uses these safeguards after deleting any uploaded files.
- Existing development migration history is not re-applied by this documentation work. Production has not been queried or changed.

## Verification boundary

The migration files have been reconciled to the applied development history and ordered by their recorded versions. A full replay on a second clean disposable Supabase project has **not** been run; that remains a pre-launch reproducibility check. Do not run these development migrations against the production project.

- Migration `20261203102556_add_privacy_first_site_analytics.sql` adds opt-in anonymous page-view tracking for the rental and moving public pages. Raw event rows are not directly readable or writable through the Data API; public tracking is restricted to a validated RPC, and reporting is admin-only. It stores a temporary browser-session identifier, clean page path, coarse referrer host and timestamp only; no IP address, name, phone number, password or full URL query string is collected.
