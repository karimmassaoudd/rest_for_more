# Sequence diagrams

The four main flows step by step: who calls whom, in what order, and what happens when something fails. The error paths matter most: they're the safe behaviour the next developer must not break.

## 1. Continue with Google

Code: `signInWithGoogle()` in `lib/services/auth/auth_flow.dart`.

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as Rest For More app
    participant Google as Google account picker
    participant Clerk
    User->>App: Tap Continue with Google
    App->>App: Make a new one-time nonce
    App->>Google: Open the account picker (Web client ID + nonce)
    alt User picks an account
        Google-->>App: ID token
        App->>Clerk: Sign in with the Google ID token
        Clerk->>Clerk: Check the token (made for our client, nonce not used before)
        alt Google account already known
            Clerk-->>App: Signed in
        else New Google account
            Clerk-->>App: Account created and signed in
        end
        App->>App: Backup check (see diagram 3)
        App-->>User: Home
    else User closes the picker
        Google-->>App: Cancelled
        App-->>User: Stays on the log-in screen
    end
```

The sign-in happens in Google's own account picker on the phone: no browser and no redirect. The nonce is a random value Clerk accepts only once, so a stolen token can't be reused.

## 2. Focus session

Code: `lib/services/focus/session_controller.dart`, `session_store.dart`, `blocking_service.dart`, and the block screen in `app_blocker_modified/` (Kotlin).

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant Timer as Timer screen (SessionController)
    participant Store as SessionStore
    participant Blocking as BlockingService
    participant Plugin as Blocker plugin (Kotlin)
    participant Save as data_manager (save file)
    User->>Timer: Choose a time, tap Start
    Timer->>Blocking: Check permissions (accessibility, exact alarms)
    Timer->>Store: Save end time, breaks allowed, profile
    Timer->>Blocking: Start blocking the profile
    Blocking->>Plugin: Set block screen text, block the apps (not the always-available ones)
    alt Blocking failed
        Timer->>Store: Undo everything
        Timer-->>User: Back to choosing a time, nothing saved
    else Apps blocked
        Timer->>Store: Save start time, planned length, blocked apps
        Timer->>Timer: Countdown and end alarm
        User->>Plugin: Opens a blocked app
        Plugin-->>User: Block screen with the time left
        alt Time up
            Plugin->>Plugin: Unblock at the end time, also when the app is closed
        else User taps Stop in the app
            Timer->>Blocking: Stop blocking
        else Emergency unlock on the block screen
            Plugin->>Plugin: Unblock, remove the end time, leave a note
            Note over Timer,Plugin: The app reads the note when it opens again
        end
        Store->>Save: Save the session in focusSessions with its end reason
    end
```

The saved end time is the truth, on both sides: the app and the plugin each check it, so the session ends on time even when the app is closed or the phone restarted.

## 3. Backup and restore

Code: `lib/services/backup/backup_service.dart`, `widgets/backup/restore_offer_listener.dart`.

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as Rest For More app (BackupService)
    participant Clerk
    participant DB as Supabase backups table
    Note over App,DB: After login, at app start and when the app comes back to the front
    App->>Clerk: Ask for the session token
    Clerk-->>App: Short-lived token
    App->>DB: Read updated_at (time of the last backup)
    alt Phone has no data and a backup exists
        App->>DB: Read data
        App-->>User: Welcome back, load the backup from this date?
        alt Load
            App->>App: Replace save file, focus profiles and always-available apps
        else Not now
            App->>App: Remember it, don't offer this backup again
        end
    else Phone has data and the last backup is 7 days old or more
        App->>DB: Save data and updated_at (quietly, never an error)
    end
    User->>App: Back up now (Profile)
    App->>DB: Save data and updated_at
    alt Saved
        DB-->>App: New updated_at
        App-->>User: Last backup: time
    else Offline or error
        App-->>User: Clear message, nothing on the phone changes
    end
```

The weekly backup never replaces a backup with an empty phone (e.g. right after a reinstall), and never overwrites a backup the user said "Not now" to. Restoring isn't possible while a focus session or routine is running.

## 4. Delete account

Code: `_deleteAccount()` in `lib/screens/profile/profile_screen.dart`, `deleteAccountOnServer()` in `backup_service.dart`, and `supabase/functions/delete-account/index.ts`.

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as Rest For More app
    participant Fn as Edge Function delete-account
    participant Clerk
    participant DB as Supabase backups table
    User->>App: Delete account (Profile)
    App-->>User: Are you sure?
    User->>App: Confirm
    App->>Fn: Request with the Clerk session token
    Fn->>Clerk: Check the token (with the Clerk secret key)
    alt Token not valid
        Fn-->>App: 401 not logged in
        App-->>User: Error message, stays logged in
    else Token valid
        Fn->>Clerk: Delete the user (already deleted counts as done)
        Fn->>DB: Delete the user's backup row (service role)
        alt Both deleted
            Fn-->>App: 200 ok
            App->>Clerk: Sign out on the phone
            App-->>User: Welcome screen, phone data stays as a guest
        else Clerk or backup delete failed
            Fn-->>App: 500 account or backup not deleted
            App-->>User: Error message, stays logged in, trying again is safe
        end
    end
```

On any error the user stays logged in and sees a message; nothing on the phone is deleted. Trying again is safe: if Clerk already deleted the account, the function carries on and deletes the backup. The Clerk secret key lives only in the function, never in the app.
