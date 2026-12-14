# Decisions

Why the app is built the way it is. One short file per decision, so the next team doesn't undo a choice that was made for a reason.

## How to write one

Name the file `NNNN-short-title.md` (e.g. `0001-supabase-over-firebase.md`) and use this template:

    # NNNN. Title

    **Date:** YYYY-MM-DD · **Status:** Accepted / Replaced by NNNN · **Decided by:** team / clients

    ## Context
    What problem we had, in 2–3 sentences.

    ## Options
    - Option A: pros and cons
    - Option B: pros and cons

    ## Decision
    What we chose.

    ## Why
    The main reasons.

    ## Consequences
    What this means now: what got easier, what got harder, what to watch out for.

Never delete an old decision. If it changes, write a new one and set the old one to "Replaced by NNNN".

<!-- TODO list from the handover checklist. Delete this section when the decisions are written. -->

## TODO

### Platform and accounts

- [ ] 0001 Android only: blocking needs native code per platform; we built Android and never started iOS
- [ ] 0002 Clerk for login (Sprint 4): accounts are optional, guests use the app without one; `clerk_flutter` is beta, so the version is pinned
- [ ] 0003 Supabase over Firebase for backup (8 Dec): Firebase's security rules need Firebase's own login, and linking Clerk to Firebase needs the paid plan; Supabase accepts Clerk logins on the free tier
- [ ] 0004 Delete account through a Supabase Edge Function (11 Dec): deleting from the app didn't work (the Clerk package logged out first, so Clerk refused), and the Clerk secret key must never be on the phone
- [ ] 0005 Keys in `env.json` with `env.example.json` (REST-186): `clerk.json` was tracked by git by mistake and got overwritten on branch switches
- [ ] 0006 Shared debug keystore in the repo: so Google sign-in works on every laptop with one Android client
- [ ] 0007 The clients set up their own Clerk and Google projects from our guides, instead of us transferring ours (14 Dec)

### Data

- [ ] 0008 One save file (`LocalSaveFile.json`) through `data_manager` (8 Dec): all user data in one place, which made backup and clear-data simple
- [ ] 0009 Save each session, not totals: Progress calculates totals, so new statistics also work on old data
- [ ] 0010 Backup once a week automatically plus "Back up now", only when logged in (8 Dec)
- [ ] 0011 "Clear data on this phone" in the app (REST-188): first left out because Android settings can do it, added later. Check the reason

### Behaviour

- [ ] 0012 Emergency unlock ends the whole session (Sprint 2), and is recorded for sessions and routines (REST-155, REST-156)
- [ ] 0013 The block screen button opens the running timer, not the phone's home screen (Sprint 2): the timer shows progress and the way to stop, instead of a home screen full of other apps
- [ ] 0014 Built-in profiles (Focus, Read, Morning, Evening) keep their name and icon (8 Dec)
- [ ] 0015 Month calendar on Progress hidden until the clients decide

### Documentation

- [ ] 0016 Docs live in the repo next to the code; diagrams in Mermaid inside the `.md` files (14 Dec)
