# Limitations

What the app doesn't do, or can't do on a phone. These are choices or platform limits, not bugs.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Platform

- [ ] Android only. Never built or tested on iOS, even though some packages have iOS parts (`live_activity_kit`, the iOS side of `app_blocker`, iOS launcher icons)

### 2. Blocking

- [ ] Blocking uses Android's accessibility service. If the user turns it off in Settings, or force-stops the app, blocking stops. It can't be made impossible to get around; the app aims to be as strict as Android allows, with a deliberate emergency unlock
- [ ] What the app shows when a permission is missing or revoked
- [ ] Emergency unlock ends the whole session or routine, and is recorded

### 3. Data and backup

- [ ] Backup only when logged in, and only when the app starts or comes back to the front (no backup while it's closed)
- [ ] Data on the phone is lost on uninstall unless it was backed up
- [ ] If someone else logs in on the same phone, the weekly backup uploads that phone's data to their account (open question for the clients)

### 4. Language

- [ ] Most screens outside onboarding, Profile and backup are English only (REST-187, backlog)

### 5. Not built (see `../07-future/roadmap.md`)

- [ ] 14-day plan, NFC card, Google Play release, iOS. Month calendar on Progress hidden until the clients decide

### 6. Accounts in their current state

- [ ] Clerk runs as a development instance and Google sign-in is in Testing (max 100 listed test users, sign-in expires after 7 days). See `../01-setup/`

### 7. What the app doesn't claim

- [ ] The app doesn't measure sleep and doesn't promise better sleep or focus. A finished session shows the timer ran, not that the phone was put away (clients' brief)
