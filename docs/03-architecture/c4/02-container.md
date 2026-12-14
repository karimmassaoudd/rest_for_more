# C4 level 2: Containers

One step closer: the parts that run separately and how they talk to each other.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### Diagram

- [ ] Mermaid `C4Container`

### What it shows

- [ ] On the phone: Flutter app (Dart), `LocalSaveFile.json`, SharedPreferences, `app_blocker_modified` plugin (Kotlin: accessibility service and block screen)
- [ ] Outside: Clerk, Supabase Postgres (`backups` table), Supabase Edge Function `delete-account`, Google
- [ ] Arrows with the technology: method channel (app ↔ plugin), HTTPS + Clerk token (app → Supabase), Clerk secret key (function → Clerk)

### What it explains

- [ ] Where each kind of data lives (links to `../../04-data/data-storage.md`)
- [ ] Why the delete-account step runs on the server: the Clerk secret key must never be on the phone
- [ ] Which part needs a full rebuild when it changes (the Kotlin plugin)
