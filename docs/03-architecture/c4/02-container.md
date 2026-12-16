# C4 level 2: Containers

One step closer: the parts that run separately, where they run, and how they talk to each other.

## Diagram

```mermaid
flowchart TB
    user(["User"])

    subgraph phone ["Android phone"]
        app["Rest For More app<br>Flutter, Dart"]
        savefile[("LocalSaveFile.json<br>routines, history, unlocks, icons")]
        prefs[("SharedPreferences<br>settings, running session")]
        plugin["Blocker plugin<br>Kotlin: accessibility service,<br>block screen"]
    end

    subgraph cloud ["Cloud"]
        clerk["Clerk<br>accounts and login"]
        db[("Supabase Postgres<br>backups table")]
        fn["delete-account<br>Supabase Edge Function"]
    end

    google["Google<br>account picker"]

    user -->|"uses"| app
    app -->|"reads, writes"| savefile
    app -->|"reads, writes"| prefs
    app -->|"block, unblock"| plugin
    plugin -->|"end times, unlock notes"| prefs
    app -->|"Continue with Google"| google
    app -->|"login, tokens"| clerk
    app -->|"backup, restore"| db
    app -->|"delete account"| fn
    fn -->|"delete the user"| clerk
    fn -->|"delete the row"| db
    db -.->|"trusts Clerk tokens"| clerk

    classDef person fill:#08427b,stroke:#052e56,color:#ffffff
    classDef container fill:#438dd5,stroke:#2e6295,color:#ffffff
    classDef external fill:#8a8a8a,stroke:#5e5e5e,color:#ffffff
    class user person
    class app,savefile,prefs,plugin,fn,db container
    class clerk,google external
```

Cylinders are places where data is stored. The pink box is the phone and the green box is the cloud.

## What it shows

- **On the phone:** the Flutter app, two places it stores data, and the Kotlin blocker plugin. Where each piece of data lives is in `../../04-data/data-storage.md`.
- **App and plugin share the session times** through SharedPreferences: the plugin reads the end time to unblock on time and to show the time left on the block screen, even when the app is closed, and leaves a note after an emergency unlock that the app picks up later.
- **Plugin changes need a full rebuild** (stop and run again); hot restart only reloads the Dart code.
- **In the cloud:** the app reaches the database directly, with the user's Clerk token. Row-level security makes sure each user only reaches their own row.
- **Why delete-account runs on the server:** deleting a Clerk user needs the Clerk secret key, which must never be in the app. The function also uses the service role, which only exists on the server.
- **Google** only shows the account picker; Clerk does the actual login with the token Google returns (`../sequence-diagrams.md`).
