# Architecture overview

Rest For More is an Android app built in Flutter. Everything works offline as a guest: routines, focus sessions and progress are stored on the phone, and apps are blocked by a native Android plugin. Login (Clerk) and backup (Supabase) are optional extras on top. Start here; every other architecture page goes one step deeper.

## The big picture

```mermaid
architecture-beta
    group phone(disk)[Android phone]
    group cloud(cloud)[Cloud]

    service app(server)[Flutter app] in phone
    service savefile(disk)[Save file] in phone
    service blocker(server)[Blocker plugin] in phone
    service clerk(internet)[Clerk login] in cloud
    service supabase(database)[Supabase backup] in cloud

    app:L --> R:savefile
    app:B --> T:blocker
    app:R --> L:clerk
    app:R --> L:supabase
    supabase:T --> B:clerk
```

The app saves everything in one file on the phone and tells the blocker plugin which apps to block. Only for an account does it talk to Clerk, and only for a backup to Supabase, which trusts Clerk's login. (If GitHub can't draw this diagram type, see `c4/02-container.md` for the same parts.)

## The stack

| Part                                                                                                                 | What it does                                                             | Why we chose it                                             |
| -------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ | ----------------------------------------------------------- |
| Flutter (Dart)                                                                                                       | The whole app: screens, timers, routines, progress                       | One codebase; the team knew it                              |
| go_router (`lib/router.dart`)                                                                                        | Navigation between screens                                               | Clear routes in one file                                    |
| Small services with `ValueNotifier` / `ChangeNotifier` (e.g. `RoutineSessionController.instance`, `ThemeController`) | App state                                                                | Simple and enough for this app; no state management package |
| `LocalSaveFile.json` via `services/data_layer/data_manager.dart`                                                     | All user data in one file                                                | One place to save, back up and clear (`../decisions/`)      |
| `app_blocker_modified/` (Kotlin)                                                                                     | Blocks apps with Android's accessibility service, shows the block screen | Blocking needs native Android code                          |
| Clerk (`clerk_flutter`)                                                                                              | Accounts: email + password, email codes, Google                          | Accounts are optional; Clerk handles passwords safely       |
| Supabase                                                                                                             | One backup per user, delete-account function                             | Accepts Clerk logins on the free plan (`../decisions/`)     |
| `flutter_localizations` + `.arb` files                                                                               | English and Dutch texts                                                  | Language setting on Profile                                 |

## Rules the design follows

- **Offline first:** a guest can use everything except account and backup. Clerk starts in the background, so a slow connection never blocks the first screen.
- **Saved end times are the truth:** focus sessions and routines save their end time, and both the app and the plugin check it. Closing the app or restarting the phone doesn't break a session.
- **One save file:** every save goes through `data_manager`; no screen writes files itself. Each session and day is saved on its own; Progress calculates totals.
- **Secrets stay on the server:** the app only holds public keys (`env.json`); the Clerk secret key lives only in the Supabase function.
- **Android only:** blocking is native code per platform; iOS was never started (`../02-product/limitations.md`).

## Where to read next

| Question                                                             | Page                                      |
| -------------------------------------------------------------------- | ----------------------------------------- |
| What does the app connect to?                                        | `c4/01-context.md`                        |
| Which parts run where, and how do they talk?                         | `c4/02-container.md`                      |
| How is the Flutter app organised inside?                             | `c4/03-component.md`, `file-structure.md` |
| What data is there?                                                  | `class-diagram.md`, `../04-data/`         |
| How do login, sessions, backup and delete account work step by step? | `sequence-diagrams.md`                    |
| Which states do a session and a routine go through?                  | `state-diagrams.md`                       |
| What can a user do, and where on screen?                             | `use-cases.md`, `app-map.md`              |
| Why was it built this way?                                           | `../decisions/`                           |
