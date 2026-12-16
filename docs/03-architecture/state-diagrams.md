# State diagrams

The states a focus session and a routine go through, what moves them from one state to the next, and what's saved at the end. Code: `lib/services/focus/session_controller.dart` + `session_store.dart`, and `lib/services/routines/routine_session_controller.dart`.

## Focus session

```mermaid
stateDiagram-v2
    state "Choosing a time" as Choosing
    state "Starting" as Starting
    state "Running (apps blocked)" as Running
    state "On a break" as OnBreak
    state "Time up" as TimeUp
    state "Stopped" as Stopped
    state "Emergency unlock" as Unlocked

    [*] --> Choosing
    Choosing --> Starting : Start
    Starting --> Choosing : blocking failed, everything undone
    Starting --> Running : apps blocked, end time saved
    Running --> OnBreak : Take a break (if one is left)
    OnBreak --> Running : 5 minutes over
    Running --> TimeUp : end time reached
    Running --> Stopped : Stop
    OnBreak --> Stopped : Stop
    Running --> Unlocked : Emergency unlock on the block screen
    TimeUp --> [*] : saved in history
    Stopped --> [*] : saved in history
    Unlocked --> [*] : saved in history
```

- **Starting** saves the end time, blocks the profile's apps and schedules the end alarm. If blocking fails, everything is undone and nothing is saved, so the history never holds a session that didn't really start.
- **Running:** the saved end time is the truth. Closing the app, locking the phone or restarting it doesn't stop the session; when the app opens again it continues, or finishes it if the time has passed.
- **Breaks:** 5 minutes each. Sessions under 30 minutes get none; longer ones get one per full hour (at least one). The end time moves back by the length of the break (`models/focus/pause_rules.dart`).
- **The end:** the session is saved to `focusSessions` with its `endReason`: `timeUp`, `stopped` or `emergencyUnlock`. The emergency unlock happens on the block screen (Kotlin plugin), which leaves a note that the app picks up.

## Routine (morning or evening)

```mermaid
stateDiagram-v2
    state "Not started" as NotStarted
    state "Active (apps blocked)" as Active
    state "Over" as Over
    state "Ended early" as EndedEarly

    [*] --> NotStarted
    NotStarted --> NotStarted : refused, a focus session or the other routine is running
    NotStarted --> Active : first step started

    state Active {
        state "No step running" as Waiting
        state "Step running" as StepRunning
        state "Step paused" as StepPaused
        state "All steps ticked" as AllTicked
        [*] --> StepRunning
        StepRunning --> StepPaused : Pause
        StepPaused --> StepRunning : Resume
        StepRunning --> Waiting : step ticked
        Waiting --> StepRunning : next step started
        Waiting --> AllTicked : last step ticked
    }

    Active --> Over : blocked-until time reached
    Active --> EndedEarly : End routine
    Active --> EndedEarly : Emergency unlock on the block screen
    Over --> [*] : apps unblocked
    EndedEarly --> [*] : apps unblocked, saved in routineUnlocks
```

- **Starting:** the first started step blocks the apps of the routine's focus profile ("Morning" or "Evening"). The routine is refused while a focus session or the other routine is running, so nothing is silently overwritten (scenario T13).
- **Blocked until:** now + the minutes of the open steps + 15 minutes of phone-free time (`graceMinutes`). It's recalculated on every started step and only ever moves later; a long pause pushes it later too.
- **All steps ticked:** the apps **stay blocked** until the blocked-until time. The time after a routine is meant to be phone-free.
- **Ended early:** "End routine" (with a confirmation) or the emergency unlock both end the routine now, unblock the apps, and are saved in `routineUnlocks`. Progress shows them as "ended early".
- **No permission:** the routine still runs, but nothing is blocked, and the routine screen shows a "No apps are blocked" hint with a way to grant permission and block for the rest of the routine.
- Like focus sessions, the routine's times are saved, so closing the app doesn't stop it; the block screen unblocks on time even when the app is closed.

## Compared with the clients' proposal (brief 05)

The clients proposed one state machine around the NFC card: `idle → selecting → awaiting_scan → activating → active → awaiting_unlock → releasing`, plus `emergency` and `permission_lost`.

| Their state                        | In our app                           | Why                                                                                   |
| ---------------------------------- | ------------------------------------ | ------------------------------------------------------------------------------------- |
| `idle`, `selecting`                | Choosing a time                      | Same idea                                                                             |
| `awaiting_scan`, `awaiting_unlock` | —                                    | No NFC card yet; sessions start and stop in the app                                   |
| `activating`                       | Starting                             | Like their advice: if blocking fails, nothing claims to be active                     |
| `active`                           | Running / Active                     | Same                                                                                  |
| `releasing`                        | —                                    | Unblocking happens right away when a session ends                                     |
| `emergency`                        | Emergency unlock                     | Always possible, ends the whole session or routine, and is recorded                   |
| `permission_lost`                  | Routines: "No apps are blocked" hint | Focus sessions show nothing yet: the timer keeps running without blocking (see below) |

## Checked in the code (16 Dec 2026)

- **Focus session during a routine (T13):** refused. The Start button shows "Your morning routine is still running. You can start a focus session when it's over." Starting a routine during a focus session was already refused, so both directions are covered.
- **Accessibility turned off during a focus session (T12):** the timer keeps running, but no apps are blocked and the timer screen shows no warning. The "App blocking is off" banner on Home doesn't show either, because Home goes straight to the running timer. This is a known gap; a fix would check the permission when the timer screen comes back to the foreground and show the same banner there.
- [ ] Confirm T12 on a real phone: start a session, turn off Accessibility for Rest For More in Settings, go back to the app.
