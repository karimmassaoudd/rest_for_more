# Android: build and release

How to build an installable version of the app, and what it would take to publish it on Google Play. The app is not on Google Play; nothing in section 3 has been done.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. What we hand over

- [ ] The build the client gets: release APK, version (`1.0.0+1` in `pubspec.yaml` now), commit, and which keys it was built with (development)
- [ ] It's signed with the shared debug key (`buildTypes.release` uses the debug signing config in `android/app/build.gradle.kts`). Fine for installing by hand, not for Google Play
- [ ] How to install it on a phone: allow installing unknown apps, open the APK, grant the permissions the app asks for (see `local-development.md`)

### 2. Build a release version yourself

- [ ] Command: `flutter build apk --release --dart-define-from-file=env.json` (and `flutter build appbundle` for Google Play)
- [ ] Own release key: create a keystore and `android/key.properties` (both never committed), and point `buildTypes.release` at them. Losing that keystore means no more updates to a published app
- [ ] Before a build: app name, icon (`dart run flutter_launcher_icons`), version number in `pubspec.yaml`
- [ ] Package name: `applicationId` is `com.restformore.app`, the same ID as in the clients' original code. The clients' brief asks every team for its own ID, so versions don't overwrite each other on one phone. Decide the final ID with the client. (The Kotlin `namespace` is still `com.example.flutter_application_rest_for_more`; only internal, but worth renaming once)
- [ ] Test the release build on a real phone: login, Google (needs the release key's SHA-1 in Google Cloud once there is one, see `google-sign-in.md`), blocking, backup

### 3. What publishing on Google Play would take (not done)

- [ ] Play Console developer account. New personal accounts must run a closed test with at least 12 testers for 14 days before going public; organisation accounts skip this
- [ ] Sensitive permissions in the app and the plugin, each needing a Play Console declaration and a clear explanation in the app. This is the biggest risk for approval:
  - Accessibility service (the blocking itself)
  - `QUERY_ALL_PACKAGES` (the list of installed apps to block)
  - `SCHEDULE_EXACT_ALARM` and `USE_FULL_SCREEN_INTENT` (Google Play limits these to apps like alarms and calling; check whether a focus timer qualifies, or what to change)
- [ ] Store listing: name, description, screenshots, icon, privacy policy URL, support contact, age rating, Data safety form
- [ ] Target API level (`targetSdk` comes from Flutter) must meet Google Play's current requirement. Check
- [ ] Play App Signing: Google keeps the signing key; add its SHA-1 to the Android client in Google Cloud
- [ ] Store build uses the production keys (Clerk production instance, Google project "In production")
