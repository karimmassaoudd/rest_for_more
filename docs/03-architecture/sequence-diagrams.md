# Sequence diagrams

The main flows step by step: who calls whom, in what order, and what happens when something fails.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### Diagrams (one Mermaid `sequenceDiagram` each, with the error path as an `alt` block)

- [ ] Continue with Google: user → app → Google account picker → token → Clerk → logged in (or new account). Error path: cancelled
- [ ] Focus session: choose profile and time → `BlockingService` → plugin blocks apps → user opens a blocked app → block screen → emergency unlock or time up → entry saved through `data_manager`
- [ ] Backup and restore: "Back up now" and the weekly backup → Clerk token → Supabase `backups`; restore after login → ask → write back → recreate profiles. Error path: offline, nothing on the phone changes
- [ ] Delete account: app → Edge Function → checks the Clerk token → deletes the Clerk account → deletes the backup row → app logs out. Error path: the account stays and the user sees a message

### What they explain

- [ ] The order of steps that's hard to see in the code, especially across the app, the plugin and the server
- [ ] What happens when something fails, so the next developer doesn't break the safe behaviour
