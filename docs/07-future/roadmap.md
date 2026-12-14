# Roadmap

Work that isn't finished, what's needed before the app can go live, and technical debt. New ideas go in `feature-suggestions.md`.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Format

- [ ] One entry per item: what | why it matters | rough size (S / M / L) | depends on | story (REST-xxx) or branch
- [ ] Ordered by what the clients need first

### 2. Unfinished features

- [ ] 14-day plan / programme: "14-day plan" still opens a "coming soon" screen. Check the state of `Feature-Melita-programme` and what's left
- [ ] Onboarding answers aren't saved yet (TODO in `questions_screen.dart`), so nothing can use them for personalisation
- [ ] Dutch translation of the whole app (REST-187, backlog): most screens outside onboarding, Profile and backup are English only
- [ ] Month calendar on Progress: built but hidden until the clients decide
- [ ] NFC card: pairing, starting and stopping a strict session. Not started
- [ ] iOS version: not started. Needs an Apple Developer account, a Mac with Xcode, the Family Controls entitlement and native Screen Time blocking

### 3. Before the app can go live

- [ ] Final package name with the clients (`com.restformore.app` is the ID from their original code)
- [ ] Own release keystore; release builds are still signed with the debug key
- [ ] Clerk production instance, Google project "In production", Supabase owned by the clients (see `../01-setup/`)
- [ ] Privacy policy and terms on the clients' domain (see `../legal/`)
- [ ] Google Play: the sensitive permissions (accessibility, `QUERY_ALL_PACKAGES`, exact alarms, full-screen alarm) need declarations, and some may need another approach (see `../01-setup/android-release.md`)

### 4. Data and backup

- [ ] Backup while the app is closed (now only when it starts or comes back to the front)
- [ ] Own timer presets, theme and language aren't in the backup. Add them, or decide it's fine
- [ ] Someone else logging in on the same phone gets this phone's data in their backup. Ask the clients whether the app should ask first

### 5. Technical debt

- [ ] `clerk_flutter` / `clerk_auth` are beta (`0.0.18-beta`); update carefully and test every login flow
- [ ] Kotlin `namespace` still `com.example.flutter_application_rest_for_more`
- [ ] Old storage keys kept for the one-time move to the save file; remove when no old installs are left
- [ ] Clean up old branches on GitHub; make sure `main` has the final work

### 6. Tests still to do

- [ ] Scenarios marked "not applicable" in `../06-testing/test-results.md` become due when their feature is built
- [ ] A proper usability test with the clients' test group, if it wasn't done
