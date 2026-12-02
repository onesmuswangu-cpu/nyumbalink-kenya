# Supabase migration history

The `supabase/migrations/` directory contains the ordered SQL migration source reconstructed from the isolated development project's `supabase_migrations.schema_migrations` history on 2 December 2026.

- There are 65 recorded migration versions in the development project.
- The one-time development administrator bootstrap at version `20261201091812` was **not** copied as an executable one-time promotion. Its portable `prevent_profile_role_change()` guard definition is preserved in `20261201091812_first_admin_role_change_guard.sql`.
- Use `supabase/manual/dev_first_admin_bootstrap.sql` only when preparing a separate, empty development project and after creating and confirming the intended first Auth user.
- Existing development migration history is not re-applied by this documentation work. Production has not been queried or changed.

## Verification boundary

The migration files have been reconciled to the applied development history and ordered by their recorded versions. A full replay on a second clean disposable Supabase project has **not** been run; that remains a pre-launch reproducibility check. Do not run these development migrations against the production project.
