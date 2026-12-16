# Database

Rest For More uses one table in Supabase, `backups`, and only for backups: one row per logged-in user. Login stays with Clerk, and everything else lives on the phone (see `data-storage.md`). Setup steps are in `../01-setup/supabase.md`; the SQL is in `supabase/setup.sql`.

## Diagram

```mermaid
erDiagram
    CLERK_USER ||--o| BACKUPS : "has at most one"
    CLERK_USER {
        text id PK "Clerk user id (user_...), lives in Clerk"
    }
    BACKUPS {
        text user_id PK "Clerk user id, taken from the login token"
        jsonb data "the whole backup, see below"
        text app_version "never filled yet, see open items"
        timestamptz updated_at "time of the last backup"
    }
```

The user isn't a table in Supabase: users live in Clerk. Each user has no backup or exactly one, because `user_id` is the primary key, so a new backup replaces the old one.

## The columns

| Column        | Type              | Filled by                                    | Meaning                                                            |
| ------------- | ----------------- | -------------------------------------------- | ------------------------------------------------------------------ |
| `user_id`     | text, primary key | Supabase, from the Clerk login token (`sub`) | Whose backup this is. The app never sends it, so it can't be faked |
| `data`        | jsonb             | the app                                      | The whole backup (next section)                                    |
| `app_version` | text              | nobody yet                                   | Meant for the app version that made the backup                     |
| `updated_at`  | timestamptz       | the app, on every backup                     | When the last backup was made; shown as "Last backup: …"           |

## What's in `data`

The backup format is defined in `lib/services/backup/backup_payload.dart`:

| Key                   | Contents                                                          |
| --------------------- | ----------------------------------------------------------------- |
| `version`             | Backup format version, now `1`                                    |
| `saveFile`            | The whole `LocalSaveFile.json`: routines, history, unlocks, icons |
| `profiles`            | Focus profiles: id, name and blocked apps                         |
| `alwaysAvailableApps` | Per profile id, the apps that stay available                      |

An older app refuses a backup with a higher `version` instead of restoring half of it. Not in the backup: own timer presets, theme, language and today's ticks (see `data-storage.md`).

## Access rules

Row-level security is on, so every request is checked against the user's Clerk token:

- A logged-in user can read, create, change and delete **only the row whose `user_id` is their own**. Nobody can see or list other users' backups.
- Guests (no token) can't reach the table at all.
- The `delete-account` Edge Function uses the service role, which skips these rules, but only after checking the caller's Clerk token, and only to delete that caller's own row. It needs `select` and `delete` on the table for this (`grant` in `setup.sql`).

Tested with two accounts: neither can read the other's backup (T15).

## How the app uses the table

| Action                    | What happens                                                                                                                                             |
| ------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Back up now** (Profile) | Sends `data` and `updated_at`; the row is created or replaced                                                                                            |
| **Weekly backup**         | The same, quietly, when the app starts or comes back to the front, the user is logged in, the phone has data, and the last backup is 7 days old or older |
| **Last backup**           | Reads `updated_at` after login                                                                                                                           |
| **Restore**               | Reads `data` and `updated_at`, asks the user, then replaces the data on the phone. Not possible while a focus session or routine is running              |
| **Restore offer**         | After logging in on a phone without data, the app offers the backup. "Not now" isn't asked again for the same backup                                     |
| **Delete account**        | The Edge Function deletes the Clerk account, then this row                                                                                               |

Offline or on an error, the user gets a clear message and nothing on the phone changes.

## Open items

- [ ] `app_version` is never filled: send the app version with each backup, or remove the column from `setup.sql`
