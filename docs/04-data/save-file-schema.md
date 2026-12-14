# Save file schema

The structure of `LocalSaveFile.json`, the one file on the phone that holds the user's routines and history.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Where the file is

- [ ] Android: the app's support folder (`getApplicationSupportDirectory`), not visible to the user
- [ ] Windows (running on the desktop during development): `Data/LocalSaveFile.json` in the project folder, ignored by git
- [ ] Tests use a temporary folder (`testSaveDirectory`), so they never touch the real file

### 2. Structure

- [ ] One JSON object with one key per part of the app: `morning`, `evening`, `riseTime`, `sleepTime`, `focusSessions`, `routineHistory`, `routineUnlocks`, `focusProfileIcons`
- [ ] A short example of the whole file with **synthetic** data
- [ ] One focus session entry in full, with each field explained: `v`, `startedAt`, `endedAt`, `utcOffsetMinutes`, `profileId`, `profileName`, `plannedMillis`, `breakMillis`, `breaksTaken`, `breaksAllowed`, `blockedApps`, `alwaysAvailableApps`, `endReason` (timeUp / stopped / emergencyUnlock), `emergencyUnlocks`, `emergencyUnlockCancels`, `blockedAttempts`
- [ ] One routine step, one routine day and one routine unlock entry, the same way. Check the fields in `models/routines/`

### 3. Versions and changes

- [ ] The file itself has no version number; entries carry their own (`v` in a focus session). Missing fields load as defaults, so a new optional field doesn't break old entries
- [ ] How to add a field safely, and when a new `v` is needed
- [ ] The very first format (only evening steps as a plain list) is still read and converted

### 4. Safe saving

- [ ] Writes are queued, so two saves at the same moment can't undo each other
- [ ] Each save writes to `LocalSaveFile.json.tmp` first and then swaps it in, so a crash can't leave a half-written file
- [ ] An unreadable file is kept as `LocalSaveFile.json.broken-<time>` and a fresh file is started
- [ ] Screens that show saved data listen to `saveFileChanges` and reload after every save
