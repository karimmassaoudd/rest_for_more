# Feature status

What works on which platform, as of the final commit. The app is Android only.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Format

- [ ] Commit and date at the top
- [ ] One table: Feature | Status (Works / Partial / Not built) | Tested on (device + Android version) | Story (REST-xxx) | Notes
- [ ] "Partial" always says what's missing; link to `known-issues.md` or `limitations.md`

### 2. Features to list (from the code, check each one)

- [ ] Onboarding: welcome, language, questions, tutorial, cloud-save offer
- [ ] Home: carousel, focus profile tiles
- [ ] Focus sessions: built-in profiles (Focus, Read, Morning, Evening) and own profiles with icons, blocked and always-available apps, presets and custom time, timer and notification, breaks, blocking, emergency unlock, session history
- [ ] Routines: morning and evening editor, routine flow with ticks, blocking during a routine, End routine, emergency unlocks recorded
- [ ] Progress: week summary, week strip, day card, distractions. Month calendar hidden
- [ ] Account: create account, verify email, log in, Continue with Google, forgot / reset password, log out, delete account (with backup)
- [ ] Profile: light / dark / system theme, English / Dutch (Dutch partly translated), back up now, weekly backup, load backup, restore offer after login, clear data on this phone
- [ ] Not built: 14-day plan ("coming soon"; check the state of `Feature-Melita-programme`), NFC card, iOS

### 3. Before the handover

- [ ] Every "Works" tested on the final commit, on a real phone
- [ ] Matches `../06-testing/test-results.md`
