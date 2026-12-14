# Class diagram

The main data models and how they relate.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### Diagram

- [ ] Mermaid `classDiagram`. Only models and their key fields, not every method

### What it shows

- [ ] Focus: `FocusSessionRecord` (start, profile, planned and actual length, end reason, breaks, blocked apps, emergency unlocks), `FocusProfileMeta`, `FocusSessionProgress`
- [ ] Routines: `RoutineStep`, `RoutineTime`, `RoutineUnlock`, the routine day record
- [ ] Progress: `ProgressOverview` and what it's built from
- [ ] Backup: `BackupPayload` and what it collects

### What it explains

- [ ] What one saved focus session or routine day contains, and why each session is saved separately (Progress does the maths, no totals stored)
- [ ] Which models end up in the save file and in the backup
