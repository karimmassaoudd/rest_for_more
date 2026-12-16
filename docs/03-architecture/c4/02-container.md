# C4 level 2: Containers

One step closer: the parts that run separately, where they run, and how they talk to each other.

## Diagram

```mermaid
C4Container
    title Rest For More: containers

    Person(user, "User")

    System_Boundary(phone, "Android phone") {
        Container(app, "Rest For More app", "Flutter, Dart", "Screens, timers, routines, progress, backup logic")
        ContainerDb(savefile, "LocalSaveFile.json", "JSON file", "Routines, history, unlocks, icons")
        ContainerDb(prefs, "SharedPreferences", "Key-value store", "Settings, running session, always-available apps")
        Container(plugin, "Blocker plugin", "Kotlin", "Accessibility service, block screen, focus profiles")
    }

    System_Boundary(cloud, "Cloud") {
        System_Ext(clerk, "Clerk", "Accounts and login")
        ContainerDb(db, "Supabase Postgres", "backups table", "One backup per user, row-level security")
        Container(fn, "delete-account", "Supabase Edge Function, TypeScript", "Deletes the Clerk account and the backup")
    }

    System_Ext(google, "Google", "Account picker")

    Rel(user, app, "Uses")
    Rel(user, plugin, "Sees the block screen")
    Rel(app, savefile, "Reads and writes", "data_manager")
    Rel(app, prefs, "Reads and writes")
    Rel(app, plugin, "Blocks, unblocks, manages profiles", "method channel")
    Rel(plugin, prefs, "Reads end times, leaves unlock notes")
    Rel(app, google, "Continue with Google")
    Rel(app, clerk, "Logs in, gets session tokens", "HTTPS")
    Rel(app, db, "Backs up and restores", "HTTPS + Clerk token")
    Rel(app, fn, "Deletes the account", "HTTPS + Clerk token")
    Rel(fn, clerk, "Checks the token, deletes the user", "Clerk secret key")
    Rel(fn, db, "Deletes the backup row", "service role")

    UpdateLayoutConfig($c4ShapeInRow="3", $c4BoundaryInRow="2")
```

## What it shows

- **On the phone:** the Flutter app, two places it stores data, and the Kotlin blocker plugin. Where each piece of data lives is in `../../04-data/data-storage.md`.
- **App and plugin share the session times** through SharedPreferences: the plugin reads the end time to unblock on time and to show the time left on the block screen, even when the app is closed, and leaves a note after an emergency unlock that the app picks up later.
- **Plugin changes need a full rebuild** (stop and run again); hot restart only reloads the Dart code.
- **In the cloud:** the app reaches the database directly, with the user's Clerk token. Row-level security makes sure each user only reaches their own row.
- **Why delete-account runs on the server:** deleting a Clerk user needs the Clerk secret key, which must never be in the app. The function also uses the service role, which only exists on the server.
- **Google** only shows the account picker; Clerk does the actual login with the token Google returns (`../sequence-diagrams.md`).
