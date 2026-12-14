# Database

The one Supabase table, `backups`, and how the backup flow uses it. Setup steps are in `../01-setup/supabase.md`.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Diagram

- [ ] Mermaid `erDiagram` of `backups`: `user_id` (text, primary key, the Clerk user id), `data` (jsonb), `app_version` (text), `updated_at` (timestamptz)

### 2. What's in `data`

- [ ] The backup format (`services/backup/backup_payload.dart`): `version` (now 1), `saveFile` (the whole `LocalSaveFile.json`), `profiles` (id, name, blocked apps), `alwaysAvailableApps` (profile id → apps)
- [ ] An older app refuses a backup with a higher version instead of restoring half of it

### 3. Access rules in plain words

- [ ] Row-level security is on: a logged-in user can only read, create, change and delete the row whose `user_id` matches their Clerk token. Nobody can list other users' backups
- [ ] The `delete-account` function uses the service role, and only to delete the caller's own row after checking their Clerk token
- [ ] Tested with two accounts (T15)

### 4. The backup flow

- [ ] "Back up now" on Profile, plus the automatic backup every 7 days (when the app starts or comes back to the front, logged in, and the phone has data)
- [ ] After logging in on a phone without data: the app offers the backup; "Not now" isn't asked again for the same backup
- [ ] Offline or an error: a clear message, and nothing on the phone changes
- [ ] Delete account deletes the row too
