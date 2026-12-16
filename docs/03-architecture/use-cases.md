# Use cases

What a user can do with Rest For More, seen from the user's side. A guest can do everything on the phone; a signed-in user can also back up, load a backup and manage the account.

## Diagram

### Focus and routines

```mermaid
flowchart TB
    guest(("Guest"))

    startFocus(["Start a<br>focus session"])
    takeBreak(["Take<br>a break"])
    unlock(["Use emergency<br>unlock"])
    followRoutine(["Follow<br>a routine"])
    endRoutine(["End a<br>routine early"])
    block(["Block<br>distracting apps"])
    android(("Android"))

    guest --> startFocus
    guest --> followRoutine

    takeBreak -.->|extend| startFocus
    unlock -.->|extend| startFocus
    unlock -.->|extend| followRoutine
    endRoutine -.->|extend| followRoutine
    startFocus -.->|include| block
    followRoutine -.->|include| block
    android --> block
```

### Set-up, settings and account

```mermaid
flowchart LR
    guest(("Guest"))
    user(("Signed-in<br>user"))

    subgraph setup ["Set-up, progress and settings"]
        profiles(["Set up focus profiles"])
        editRoutines(["Edit routines"])
        progress(["Check progress"])
        settings(["Change theme and language"])
        manual(["Read the manual"])
        clearData(["Clear data on this phone"])
    end
    subgraph account ["Account"]
        createAccount(["Create an account or log in"])
        backup(["Back up"])
        loadBackup(["Load a backup"])
        deleteAccount(["Delete account"])
    end

    user -.->|"can do everything<br>a guest can"| guest
    guest --> profiles
    guest --> editRoutines
    guest --> progress
    guest --> settings
    guest --> manual
    guest --> clearData
    guest --> createAccount
    user --> backup
    user --> loadBackup
    user --> deleteAccount
```

- **A signed-in user is a guest plus more** (the dotted arrow to "Guest" in the second diagram): everything a guest can do, plus backup and account.
- Drawn as two flowcharts so they stay readable on GitHub. Mermaid's own use case diagram can't group the use cases, and its lines cross.
- **Android is an actor** because it does part of the work: its accessibility service lets the app block apps, and its alarms end sessions on time.
- **«include»:** starting a focus session or a routine always blocks apps. **«extend»:** a break, an emergency unlock or ending a routine early only happen sometimes, during one.

## The main use cases

| Use case                    | Actor          | Main steps                                                                                                        | Other paths                                                                 | Story                        | Test     |
| --------------------------- | -------------- | ----------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- | ---------------------------- | -------- |
| Start a focus session       | Guest          | Pick a profile on Home → choose a time → Start → apps are blocked until the time is up                            | Permission missing: asked first. Blocking fails: nothing starts or is saved | REST-75, REST-83             | T07, T12 |
| Take a break                | Guest          | Take a break on the timer → 5 minutes → session continues, end time moves later                                   | None left, or session under 30 minutes: no break                            | REST-82                      | —        |
| Use emergency unlock        | Guest          | Open a blocked app → block screen → Emergency unlock → confirm → session or routine ends, unlock recorded         | "Stay focused" instead: counted as resisted                                 | REST-155, REST-156           | —        |
| Set up focus profiles       | Guest          | Settings → Focus profiles → pick or create a profile → choose blocked and always-available apps, name, icon       | Built-in profiles can't be renamed or deleted                               | REST-11, REST-14, REST-7     | —        |
| Follow a routine            | Guest          | Home → routine card → start a step → tick it off → next step → apps stay blocked until the routine's time is over | Refused while a focus session or the other routine runs                     | REST-122, REST-136           | T13      |
| End a routine early         | Guest          | Routine screen → End routine → confirm → apps unblocked, recorded as ended early                                  | —                                                                           | REST-193                     | —        |
| Edit routines               | Guest          | Settings → Routines → morning or evening → add, edit, reorder steps, set times → Save                             | Unsaved changes: "Discard changes?"                                         | REST-119, REST-121           | —        |
| Check progress              | Guest          | Progress tab → week summary, week strip, day card, distractions                                                   | No data yet: empty week                                                     | REST-170, REST-171, REST-175 | —        |
| Clear data on this phone    | Guest          | Profile → Clear data → confirm → back to Home with empty data                                                     | Not possible while a session or routine runs                                | REST-188                     | —        |
| Create an account or log in | Guest          | Welcome, onboarding or Profile → Create account (email code) or Log in, or Continue with Google                   | Wrong code, forgot password (REST-108), Google cancelled                    | REST-115                     | T19      |
| Back up                     | Signed-in user | Profile → Back up now → "Last backup: …"; also automatically every week                                           | Offline: message, nothing changes                                           | REST-177, REST-178           | T15      |
| Load a backup               | Signed-in user | Profile → Load my backup → confirm; or the offer after logging in on an empty phone                               | "Not now": not asked again for that backup                                  | REST-179, REST-180           | —        |
| Delete account              | Signed-in user | Profile → Delete account → confirm → account and backup deleted → Welcome, phone data stays                       | Error: stays logged in, message, try again                                  | REST-181                     | T20      |
