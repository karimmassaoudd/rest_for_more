# Data storage

What data the app keeps, where, and what happens to it. Anything on the phone is lost on uninstall unless it was backed up.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Where everything lives (from the code, check before handover)

- [ ] Turn this into the page's main table: Data | Stored in | Key | In the backup?

  | Data                                                             | Stored in                      | Key                                              | In the backup?          |
  | ---------------------------------------------------------------- | ------------------------------ | ------------------------------------------------ | ----------------------- |
  | Routine steps, wake-up and bedtime                               | `LocalSaveFile.json`           | `morning`, `evening`, `riseTime`, `sleepTime`    | Yes                     |
  | Focus session history                                            | `LocalSaveFile.json`           | `focusSessions`                                  | Yes                     |
  | Routine history                                                  | `LocalSaveFile.json`           | `routineHistory`                                 | Yes                     |
  | Routine emergency unlocks                                        | `LocalSaveFile.json`           | `routineUnlocks`                                 | Yes                     |
  | Focus profile icons                                              | `LocalSaveFile.json`           | `focusProfileIcons`                              | Yes                     |
  | Focus profiles and blocked apps                                  | `app_blocker` plugin (Android) | –                                                | Yes                     |
  | Always-available apps per profile                                | SharedPreferences              | `alwaysAvailableApps`                            | Yes                     |
  | Own timer presets                                                | SharedPreferences              | `customPresets`                                  | **No**                  |
  | Today's routine ticks                                            | SharedPreferences              | `routine_progress_morning` / `_evening` / `_day` | No                      |
  | The running session (start, end, breaks, blocked apps, attempts) | SharedPreferences              | `session…` keys                                  | No (only while it runs) |
  | Theme, language                                                  | SharedPreferences              | `theme_mode`, `app_language`                     | No                      |
  | Welcome choice made, "Not now" to a backup offer                 | SharedPreferences              | `welcome_choice_made`, `restoreOfferDismissed`   | No                      |
  | Account (email, name, Google link)                               | Clerk                          | –                                                | –                       |
  | Backup                                                           | Supabase `backups` table       | –                                                | –                       |

- [ ] Onboarding answers are not saved yet (TODO in `screens/onboarding/questions_screen.dart`). Say so, and say where they should go if they're added
- [ ] Old keys still in the code for a one-time move (e.g. `focus_session_history_v1`, `routine_history_v1`, `routine_…_v1` in `routine_steps_storage.dart`). Check which are still needed

### 2. Rules

- [ ] All save-file reads and writes go through `services/data_layer/data_manager.dart`; no screen touches the file directly
- [ ] Each session and routine day is saved on its own; Progress calculates totals when it opens, nothing totalled is stored
- [ ] A focus session counts for the day it starts; a routine day starts at 04:00 (`dayStartHour`)

### 3. What each action removes

- [ ] Uninstall: everything on the phone
- [ ] Log out: nothing
- [ ] Clear data on this phone: the save file, app lists, today's ticks and own profiles (built-in profiles stay with no apps). Not: account, backup, theme, language
- [ ] Delete account: the Clerk account and the backup row. The phone's data stays, and the user continues as a guest
- [ ] Restore a backup: replaces the save file, profiles and always-available apps after asking

### 4. Gaps worth deciding on

- [ ] Own timer presets, theme and language aren't in the backup. Add them, or say it's on purpose
