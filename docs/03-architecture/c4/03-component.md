# C4 level 3: Components

Inside the Flutter app: the main parts, which part uses which, and where each one talks to the outside. Level 4 (code) is skipped on purpose; `../class-diagram.md` covers the models, and `../file-structure.md` lists every file.

## Diagram

### Focus, routines and progress

```mermaid
flowchart TB
    screens["Screens<br>lib/screens, lib/widgets"]

    subgraph services ["Flutter app: services"]
        focus["Focus sessions<br>SessionController, SessionStore"]
        routines["Routines<br>RoutineSessionController"]
        progress["Progress<br>ProgressOverview"]
        blocking["BlockingService"]
        alerts["Notifications<br>TimerNotificationService"]
        history["History stores<br>sessions, routine days, unlocks"]
        data["data_manager<br>one save file"]
    end

    plugin["Blocker plugin<br>Kotlin"]
    prefs[("SharedPreferences")]
    savefile[("LocalSaveFile.json")]

    screens --> focus & routines & progress
    focus --> blocking
    routines --> blocking
    focus --> alerts
    routines --> alerts
    focus --> history
    routines --> history
    progress --> history
    history --> data
    blocking --> plugin
    focus -->|"running session"| prefs
    data --> savefile

    classDef component fill:#85bbf0,stroke:#5d82a8,color:#000000
    classDef container fill:#438dd5,stroke:#2e6295,color:#ffffff
    class screens,focus,routines,progress,blocking,alerts,history,data component
    class plugin,savefile,prefs container
```

### Account and backup

```mermaid
flowchart TB
    screens["Screens<br>Welcome, account screens, Profile"]

    subgraph services ["Flutter app: services"]
        auth["Auth<br>AuthService, AuthFlow"]
        backup["Backup<br>BackupService"]
        data["data_manager<br>one save file"]
    end

    clerk["Clerk"]
    supabase["Supabase"]
    plugin["Blocker plugin<br>Kotlin"]
    savefile[("LocalSaveFile.json")]

    screens --> auth & backup
    auth -->|"login"| clerk
    backup -->|"backups, delete-account"| supabase
    backup -->|"whole save file"| data
    backup -->|"focus profiles"| plugin
    data --> savefile

    classDef component fill:#85bbf0,stroke:#5d82a8,color:#000000
    classDef container fill:#438dd5,stroke:#2e6295,color:#ffffff
    classDef external fill:#8a8a8a,stroke:#5e5e5e,color:#ffffff
    class screens,auth,backup,data component
    class plugin,savefile container
    class clerk,supabase external
```

Two diagrams, so each fits on GitHub; `data_manager` is the same part in both. Arrows point from the part that calls to the part it uses. Light blue: parts of the Flutter app. Blue: the rest of the phone. Grey: cloud services.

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
