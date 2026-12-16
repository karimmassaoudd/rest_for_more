# C4 level 1: Context

The widest view: Rest For More as one box, the people who use it, and the outside systems it depends on. For the clients, this page answers: what has to keep running, and who owns it?

## Diagram

```mermaid
C4Context
    title Rest For More: system context

    Person(guest, "Guest", "Uses the app without an account")
    Person(user, "Signed-in user", "Same as a guest, plus an account and backup")

    System(app, "Rest For More", "Android app: focus sessions, morning and evening routines, progress, app blocking")

    System_Ext(android, "Android", "Accessibility service, notifications, alarms")
    System_Ext(clerk, "Clerk", "Accounts and login")
    System_Ext(google, "Google", "Continue with Google")
    System_Ext(supabase, "Supabase", "Backups, delete-account function")

    Rel(guest, app, "Plans focus sessions and routines")
    Rel(user, app, "Uses the app, logs in, backs up")
    Rel(app, android, "Blocks apps, sets alarms, shows notifications")
    Rel(app, clerk, "Signs up, logs in, gets session tokens")
    Rel(app, google, "Opens the account picker")
    Rel(app, supabase, "Backs up, restores, deletes the account")
    Rel(supabase, clerk, "Checks tokens, deletes the user")

    UpdateLayoutConfig($c4ShapeInRow="3", $c4BoundaryInRow="1")
```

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
