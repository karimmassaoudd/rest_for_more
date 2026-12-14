# C4 level 3: Components

Inside the Flutter app: the main parts and which one uses which.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### Diagram

- [ ] Mermaid `C4Component`. Level 4 (code) is skipped on purpose: `../class-diagram.md` covers it

### What it shows

- [ ] Screens grouped by feature: onboarding, home, focus, routines, progress, profile, auth, settings
- [ ] Services: `SessionController` + `SessionStore` (focus sessions), `BlockingService`, `RoutineSessionController`, `BackupService`, `AuthService` + `auth_flow`, `data_manager` + `data_saver`, `TimerNotificationService`
- [ ] Which service talks to the plugin, Clerk or Supabase

### What it explains

- [ ] Where to start reading the code for each feature
- [ ] That all saved data goes through `data_manager` (one save file), not through each screen
