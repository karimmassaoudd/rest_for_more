# Test results

The result of every test scenario on a real phone, plus the builds that were handed over.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Format

- [ ] Commit, app version, phone and Android version at the top
- [ ] One table: ID | Scenario | Expected | Actual | Pass / Fail / Not applicable | Evidence (link) | Tested by | Date
- [ ] Evidence: short screen recordings in a shared folder, without personal data

### 2. The clients' scenarios (brief 06)

- [ ] Applies to our app, test each one:
  - T04 Deny notifications: the app stays fully usable
  - T05 Change time / pause / delete: old notifications disappear, no duplicates
  - T07 Offline and restart: the running session and data come back
  - T12 Revoke a permission (accessibility, exact alarms): the app shows that protection is limited or stopped
  - T13 Two active sessions (e.g. a focus session during a routine): an understandable choice, nothing silently overwritten
  - T15 Another user's token: no access to another person's backup
  - T17 Larger text and screen reader: the core flows work, nothing is cut off
  - T19 New install without internet: understandable start, no endless loading
  - T20 Delete account / data: agreed data removed, scheduled notifications cancelled
- [ ] Not applicable, because it isn't built. List each one with the reason:
  - T01 Intake answers persist: onboarding answers aren't saved yet
  - T02, T03, T06, T14: the 14-day programme
  - T08–T11: the NFC card
  - T16: purchases
  - T18: support form

### 3. Our own checks

- [ ] Continue with Google, password reset, back up and load backup, restore offer after login, clear data on this phone, End routine, emergency unlock (session and routine), phone restart during a session

### 4. Builds

- [ ] The installable APK that was handed over: version, commit, keys used, where to download it (see `../01-setup/android-release.md`)
