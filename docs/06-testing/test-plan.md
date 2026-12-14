# Test plan

How the app is tested: automatic tests, the clients' scenarios on real phones, and usability tests.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Automatic tests

- [ ] How to run them: `flutter test` (and `flutter analyze` before every pull request). Count at the last merge: 147. Check the final number
- [ ] How they're organised: `test/` mirrors `lib/` (`models/`, `screens/`, `services/`, `widgets/`)
- [ ] What's covered: the save file (`data_saver_test`), focus session history, Progress numbers, routines (steps, ticks, blocking, End routine, unlocks), backup format, restore offer, clear data, routine editor and dialogs
- [ ] How tests stay safe: `flutter_test_config.dart` points the save file at a temporary folder; `helpers/fake_app_blocker.dart` stands in for the real blocker plugin
- [ ] What isn't covered by automatic tests: real blocking (the Kotlin plugin), Clerk login, Supabase, notifications and alarms. These are tested by hand (section 2)

### 2. Manual tests on a phone

- [ ] The clients' scenarios T01–T20 (brief 06), run on a real Android phone and recorded in `test-results.md`
- [ ] Our own checks for what the scenarios don't cover: Continue with Google, password reset, back up / load backup, clear data on this phone, End routine, emergency unlock during a session and a routine, phone restart during a session
- [ ] Rule from the clients: a timer screenshot isn't proof of blocking. Evidence is a short screen recording of a blocked app, without personal data

### 3. Usability tests

- [ ] How they were run (protocol, participants, tasks); results in `usability-tests.md`

### 4. Go / no-go

- [ ] Before the handover: no open bug may make emergency unlock fail, claim blocking is on when it isn't, show another person's data, or lose progress (clients' rule, brief 06)
