# Supabase (cloud backup)

How to set up the backend from an empty Supabase project. The files are in `supabase/` in the repo root: `setup.sql` (the table and its rules) and `functions/delete-account/index.ts` (deletes the account and the backup together).

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. How Supabase is used in the app

- [ ] Short expl: `lib/services/backup/` (`supabase_connection.dart`, `backup_service.dart`, `backup_payload.dart`). Without the Supaanation: only for backups. One row per logged-in user, holding their data as one JSON. Login stays with Clerk: every request carries the user's Clerk token, and the table rules only allow the user's own row
- [ ] Where it is in the codebase keys the app still works; only backup is off

### 2. Set it up from zero

- [ ] Create a project (free tier, EU region), decide owner
- [ ] Add Clerk under Authentication → third-party auth (see `clerk.md`)
- [ ] Run `supabase/setup.sql` once in the SQL editor: the `backups` table, row-level security, the four rules, and the permission the delete function needs
- [ ] Add the Edge Function secret `CLERK_SECRET_KEY` (the Clerk secret key). Supabase provides `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` to functions by itself
- [ ] Deploy `delete-account`: paste `index.ts` in the dashboard editor, or `supabase functions deploy delete-account --no-verify-jwt` with the CLI
- [ ] Turn **Verify JWT off** for `delete-account`: the function checks the Clerk token itself, and Supabase can't check a Clerk token
- [ ] Copy URL + publishable key (`sb_publishable_…`) into `env.json`; **never** the service-role or secret key
- [ ] Add a first line to `setup.sql` and `index.ts` pointing here ("Setup steps: docs/01-setup/supabase.md")

### 3. Test it

- [ ] Back up, restore after a reinstall, and the weekly automatic backup
- [ ] Two accounts can't read each other's backup (T15)
- [ ] Delete account removes the Clerk account and the backup row; if it fails, the account stays and the user sees an error (T20)

### 4. Maintenance

- [ ] Check free-tier limits (inactive projects, storage). Check current Supabase rules
- [ ] Who owns the live project now, and the transfer step (invite the client as owner, or they set up their own from `supabase/`)
- [ ] If the table changes later, add a new SQL file; never edit `setup.sql` after it has run on a live project
