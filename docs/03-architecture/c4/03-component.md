# C4 level 3: Components

Inside the Flutter app: the main parts, which part uses which, and where each one talks to the outside. Level 4 (code) is skipped on purpose; `../class-diagram.md` covers the models, and `../file-structure.md` lists every file.

## Diagram

```mermaid
C4Component
    title Rest For More: components of the Flutter app

    Container_Boundary(app, "Flutter app") {
        Component(screens, "Screens", "lib/screens, lib/widgets", "Onboarding, account, home, focus, routines, progress, settings, profile")
        Component(focus, "Focus sessions", "SessionController, SessionStore", "Timer, breaks, saved end time")
        Component(routines, "Routines", "RoutineSessionController, routine storage", "Steps, blocked-until time, ticks")
        Component(blocking, "BlockingService", "Dart", "Permissions, block and unblock, block screen text")
        Component(alerts, "Notifications", "TimerNotificationService", "Timer notification and end alarm")
        Component(history, "History stores", "FocusSessionHistory, RoutineProgressStorage, RoutineUnlockHistory", "Finished sessions, routine days, unlocks")
        Component(progress, "Progress", "ProgressOverview, SavedFocusProgressRepository", "Weeks and days built from the history")
        Component(data, "data_manager", "data_manager, data_saver", "One save file, safe writes")
        Component(auth, "Auth", "AuthService, AuthFlow", "Starts Clerk, sign-up, log-in, Google")
        Component(backup, "Backup", "BackupService, SupabaseConnection", "Back up, restore, clear data, delete account")
    }

    ContainerDb_Ext(savefile, "LocalSaveFile.json", "JSON file")
    ContainerDb_Ext(prefs, "SharedPreferences", "Key-value store")
    Container_Ext(plugin, "Blocker plugin", "Kotlin")
    System_Ext(clerk, "Clerk")
    System_Ext(supabase, "Supabase")

    Rel(screens, focus, "Start, break, stop")
    Rel(screens, routines, "Start steps, end early")
    Rel(screens, progress, "Show weeks and days")
    Rel(screens, auth, "Sign up, log in")
    Rel(screens, backup, "Back up, restore, delete")
    Rel(focus, blocking, "Block the profile's apps")
    Rel(routines, blocking, "Block the routine's apps")
    Rel(blocking, plugin, "Block, unblock", "method channel")
    Rel(focus, alerts, "Schedule the end")
    Rel(routines, alerts, "Routine notification")
    Rel(focus, prefs, "Running session")
    Rel(focus, history, "Save the finished session")
    Rel(routines, history, "Save ticks and unlocks")
    Rel(progress, history, "Read")
    Rel(history, data, "Read, write")
    Rel(data, savefile, "Safe writes")
    Rel(auth, clerk, "Login", "HTTPS")
    Rel(backup, supabase, "Backups, delete-account", "HTTPS + Clerk token")
    Rel(backup, data, "Whole save file")
    Rel(backup, plugin, "Focus profiles")

    UpdateLayoutConfig($c4ShapeInRow="4", $c4BoundaryInRow="1")
```

## Where to start reading the code

| To change…                | Start in                                                                                 |
| ------------------------- | ---------------------------------------------------------------------------------------- |
| A screen or its layout    | `lib/screens/<feature>/`, shared pieces in `lib/widgets/`                                |
| Navigation                | `lib/router.dart` (see `../app-map.md`)                                                  |
| How a focus session runs  | `services/focus/session_controller.dart`, `session_store.dart`                           |
| How a routine runs        | `services/routines/routine_session_controller.dart`                                      |
| What gets blocked         | `services/focus/blocking_service.dart`, and the Kotlin plugin in `app_blocker_modified/` |
| What's saved and where    | `services/data_layer/data_manager.dart` and the history stores                           |
| Progress numbers          | `models/progress/progress_overview.dart`                                                 |
| Login                     | `services/auth/auth_flow.dart`                                                           |
| Backup and delete account | `services/backup/backup_service.dart`                                                    |

## Rules between the parts

- **Screens don't save files:** everything goes through the services, and all saving through `data_manager`.
- **Focus sessions and routines never block at the same time:** a routine refuses to start while a focus session runs, and a finished routine never unblocks a running focus session's apps.
- **Only `BlockingService` talks to the plugin for blocking;** the backup also reads and recreates focus profiles through the plugin.
- **Only `auth` talks to Clerk directly**, and only `backup` talks to Supabase.
