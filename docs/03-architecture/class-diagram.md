# Class diagram

The main data models and how they relate: what's saved on the phone (and in the backup), and what the Progress page builds from it. Only fields and the most useful getters, no other methods. Models are in `lib/models/`; the plugin's `BlockProfile` comes from `app_blocker_modified/`.

Empty boxes are classes drawn in full in another diagram on this page.

## 1. What's saved

### 1a. The backup and the save file

```mermaid
classDiagram
    direction TB

    class BackupPayload {
        +int version
        +LocalSaveFile saveFile
        +List~BlockProfile~ profiles
        +Map alwaysAvailableApps
    }
    class LocalSaveFile {
        +List~RoutineStep~ morning
        +List~RoutineStep~ evening
        +String riseTime
        +String sleepTime
        +List~FocusSessionRecord~ focusSessions
        +List~RoutineDayRecord~ routineHistory
        +List~RoutineUnlock~ routineUnlocks
        +Map focusProfileIcons
    }
    class BlockProfile {
        +String id
        +String name
        +List~String~ appIdentifiers
    }
    class FocusProfileMeta {
        +String id
        +IconData icon
        +bool isCore
    }
    class FocusSessionRecord
    class RoutineStep
    class RoutineDayRecord
    class RoutineUnlock

    BackupPayload *-- LocalSaveFile
    BackupPayload *-- BlockProfile
    FocusProfileMeta .. BlockProfile : same id
    LocalSaveFile *-- FocusSessionRecord
    LocalSaveFile *-- RoutineStep
    LocalSaveFile *-- RoutineDayRecord
    LocalSaveFile *-- RoutineUnlock
```

- **`LocalSaveFile`** isn't a class in the code: it's the JSON in `LocalSaveFile.json`, one key per part of the app (see `../04-data/save-file-schema.md`). It's drawn as a class here to show what it holds.
- **`BackupPayload`** is everything one backup holds: the whole save file, plus the focus profiles and always-available apps, which live outside the save file.
- **`BlockProfile`** belongs to the blocker plugin, which stores the profiles and their blocked apps. The app keeps its own extras per profile in **`FocusProfileMeta`** (icon, and whether it's a built-in profile that can't be renamed or deleted), linked by the same id.

### 1b. One focus session

```mermaid
classDiagram
    direction TB

    class FocusSessionRecord {
        +int v
        +DateTime startedAt
        +DateTime endedAt
        +int utcOffsetMinutes
        +String profileId
        +String profileName
        +int plannedMillis
        +int breakMillis
        +int breaksTaken
        +int breaksAllowed
        +List~String~ blockedApps
        +List~String~ alwaysAvailableApps
        +SessionEndReason endReason
        +int emergencyUnlocks
        +int emergencyUnlockCancels
        +Map blockedAttempts
        +focusMillis() int
        +completed() bool
    }
    class SessionEndReason {
        <<enumeration>>
        timeUp
        stopped
        emergencyUnlock
    }
    class BlockProfile

    FocusSessionRecord --> SessionEndReason : endReason
    FocusSessionRecord ..> BlockProfile : profileId
```

- **`FocusSessionRecord`** is one finished focus session. It keeps the profile's name as it was then, so renaming a profile later doesn't change the history. `focusMillis` is the real focus time (end − start − breaks).

### 1c. Routines

```mermaid
classDiagram
    direction TB

    class RoutineStep {
        +String title
        +String time
        +String duration
        +bool isCompleted
        +String icon
    }
    class RoutineDayRecord {
        +String date
        +int morningCompleted
        +int morningTotal
        +int eveningCompleted
        +int eveningTotal
        +List~RoutineStepResult~ morningSteps
        +List~RoutineStepResult~ eveningSteps
    }
    class RoutineStepResult {
        +String title
        +bool done
    }
    class RoutineUnlock {
        +String date
        +String period
    }

    RoutineDayRecord *-- RoutineStepResult : steps that day
    RoutineStep ..> RoutineStepResult : saved as
```

- **`RoutineStep`** is one step of the morning or evening routine as the user set it up.
- **`RoutineDayRecord`** is one routine day (starting at 04:00): the counts, plus each step with done or not done, as the routine was that day.
- **`RoutineUnlock`** is one routine that was ended early, with its date and `morning` or `evening`.
- Each session and day is saved on its own; nothing totalled is stored. That's why Progress can show new statistics for old data too.

## 2. What the Progress page builds

### 2a. From saved session to Progress session

```mermaid
classDiagram
    direction TB

    class FocusSessionRecord
    class SavedFocusProgressRepository {
        +loadSessions() List~FocusSessionProgress~
        +fromRecord(FocusSessionRecord) FocusSessionProgress
    }
    class FocusSessionProgress {
        +DateTime startedAt
        +Duration actualFocus
        +Duration breakDuration
        +int breaksTaken
        +FocusSessionEndReason endReason
        +Duration plannedDuration
        +String profileName
        +Map blockedAttempts
        +int emergencyUnlocks
        +int emergencyUnlockCancels
        +completed() bool
    }
    class FocusSessionEndReason {
        <<enumeration>>
        completed
        stopped
    }

    SavedFocusProgressRepository ..> FocusSessionRecord : reads
    SavedFocusProgressRepository ..> FocusSessionProgress : creates
    FocusSessionProgress --> FocusSessionEndReason : endReason
```

- **Two session models:** `FocusSessionRecord` is what's saved; `FocusSessionProgress` is what Progress uses, made by `SavedFocusProgressRepository.fromRecord()`. Progress never touches the save file itself.
- **End reasons:** Progress only knows `completed` (time up) and `stopped` (stopped or emergency unlock). Emergency unlocks are counted separately, through `emergencyUnlocks`.

### 2b. Weeks and days

```mermaid
classDiagram
    direction TB

    class ProgressOverview {
        +day(DateTime) ProgressDay
        +week(DateTime) ProgressWeek
    }
    class ProgressWeek {
        +List~ProgressDay~ days
        +focusTime() Duration
        +sessionCount() int
        +completedSessions() int
        +morningsDone() int
        +eveningsDone() int
        +routineUnlocks() int
        +blockedAttempts() int
        +almostUnlocks() int
        +emergencyUnlocks() int
        +resistedDistractions() int
    }
    class ProgressDay {
        +DateTime date
        +List~FocusSessionProgress~ sessions
        +RoutineDayRecord routines
        +int morningUnlocks
        +int eveningUnlocks
        +focusTime() Duration
        +completedSessions() int
        +morningDone() bool
        +eveningDone() bool
    }
    class FocusSessionProgress
    class RoutineDayRecord
    class RoutineUnlock

    ProgressOverview --> ProgressWeek : week()
    ProgressOverview --> ProgressDay : day()
    ProgressWeek *-- "7" ProgressDay : days
    ProgressDay o-- "many" FocusSessionProgress : sessions
    ProgressDay --> RoutineDayRecord : routines
    ProgressOverview ..> RoutineUnlock : counts per day
```

- **Time zones:** each session counts for the day on the clock where it started (`utcOffsetMinutes`), so travel or a clock change doesn't move it to another day.
- **"Resisted distractions"** on Progress = attempts to open a blocked app + times the user opened Emergency unlock but chose "Stay focused" (`almostUnlocks`).
