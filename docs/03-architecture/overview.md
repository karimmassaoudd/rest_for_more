# Architecture overview

One page that explains how the app is built and why, and points to every diagram. Read this first.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### Diagram

- [ ] Mermaid `architecture-beta`: two groups, "Phone" (Flutter app, save file, blocker plugin) and "Cloud" (Clerk, Supabase), with the connections between them. If GitHub can't draw it, use a `flowchart` with the same parts

### What it explains

- [ ] The stack in a few lines: Flutter + go_router, app state in small services (e.g. ThemeController.instance) with ValueNotifiers, `LocalSaveFile.json` through `data_manager`, the modified `app_blocker` plugin for blocking, Clerk for login, Supabase for backup
- [ ] Why each choice was made, in one line each, linking to `../decisions/`
- [ ] The main design rule: the app works fully offline as a guest; login and backup are optional extras that may never block the first screen
- [ ] A reading guide: which diagram answers which question (links to the files below)
