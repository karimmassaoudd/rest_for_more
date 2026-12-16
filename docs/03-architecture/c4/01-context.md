# C4 level 1: Context

The widest view: Rest For More as one box, the people who use it, and the outside systems it depends on. For the clients, this page answers: what has to keep running, and who owns it?

## Diagram

```mermaid
flowchart TB
    guest(["Guest<br>uses the app without an account"])
    user(["Signed-in user<br>also has an account and a backup"])

    app["Rest For More<br>Android app: focus sessions, routines,<br>progress, app blocking"]

    android["Android<br>accessibility service, notifications, alarms"]
    google["Google<br>Continue with Google"]
    clerk["Clerk<br>accounts and login"]
    supabase["Supabase<br>backups, delete-account function"]

    guest -->|"plans focus sessions and routines"| app
    user -->|"also logs in and backs up"| app
    app -->|"blocks apps, alarms, notifications"| android
    app -->|"account picker"| google
    app -->|"sign-up, log-in, tokens"| clerk
    app -->|"backup, restore, delete account"| supabase
    supabase -->|"checks tokens, deletes the user"| clerk

    classDef person fill:#08427b,stroke:#052e56,color:#ffffff
    classDef system fill:#1168bd,stroke:#0b4884,color:#ffffff
    classDef external fill:#8a8a8a,stroke:#5e5e5e,color:#ffffff
    class guest,user person
    class app system
    class android,google,clerk,supabase external
```

Dark blue: people. Blue: our system. Grey: outside systems we depend on.

## What it shows

- **Two kinds of users.** A guest uses everything on the phone and sends nothing anywhere. A signed-in user also has an account and a backup.
- **Android** is the most important outside system: without the accessibility permission, apps can't be blocked; without exact alarms, sessions don't end on time.
- **Clerk, Google and Supabase** are only needed for the account and the backup. If all three are down, the app still works as a guest.
- **Supabase trusts Clerk:** it accepts Clerk's login tokens, and the delete-account function asks Clerk to delete the user.
- **Not in the picture:** the NFC card and the 14-day programme are not built yet (`../../07-future/roadmap.md`).

## Who owns what

| System                                | Owned by now | At handover                                         |
| ------------------------------------- | ------------ | --------------------------------------------------- |
| Clerk, Google Cloud project, Supabase | The team     | The clients set up their own (`../../01-setup/`)    |
| Android, Google Play                  | Google       | A Play Console account if the app is ever published |
