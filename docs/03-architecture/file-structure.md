# File structure

Every file in the project with one line on what it does, so the next developer can find things and knows where new code goes.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### Diagram

- [ ] Not Mermaid: an annotated file tree in a code block (`tree /F /A lib`), with a comment after every folder and file

### What it shows

- [ ] `lib/`: `main.dart`, `router.dart`, and the folders `models/`, `screens/`, `services/`, `widgets/`, `theme/`, `l10n/`
- [ ] `test/`, `supabase/`, and only the Kotlin files we changed in `app_blocker_modified/`
- [ ] Generated files (`l10n/app_localizations*.dart`) marked "generated, don't edit"

### What it explains

- [ ] The rule per folder: `models/` = data only, `services/` = logic and storage (no UI), `screens/` = one full screen each, `widgets/` = reusable pieces, `theme/` = colours and fonts
- [ ] Where a new feature's files go
- [ ] Commit at the top; regenerate in the final commit
