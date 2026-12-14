# Local development

How to get the app running on your own laptop, on an emulator and on a real Android phone. The app is Android only.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Install

- [ ] Flutter with Dart 3.13.2 or newer (`sdk: ^3.13.2` in `pubspec.yaml`), Android Studio with the Android SDK, VS Code (optional)
- [ ] JDK 17: the Android build uses Java 17 (`build.gradle.kts`). The JDK that comes with Android Studio works
- [ ] `flutter doctor` shows no errors for Android (Xcode / iOS lines can be ignored)

### 2. Run it

- [ ] Clone the repo, switch to the branch the client builds from (see `git-workflow.md`), `flutter pub get`
- [ ] Copy `env.example.json` to `env.json` and fill in the values (see `secrets-and-config.md`)
- [ ] Run with the **"Rest For More"** launch config in VS Code, or `flutter run --dart-define-from-file=env.json`. The second config, "Flutter (lib\main.dart)", doesn't load `env.json`, so login and backup don't work with it
- [ ] Everyone signs debug builds with the same key from the repo (`android/app/debug.keystore`), so Google sign-in works on every laptop without extra setup
- [ ] After a change in the Kotlin plugin (`app_blocker_modified/`): stop the app and run it again; hot restart isn't enough

### 3. Emulator or real phone

- [ ] Emulator: which Android version you used, and that blocking, routines and backup work there
- [ ] Emulator without internet (Clerk shows "Failed host lookup"): toggle airplane mode, Cold Boot in Device Manager, or turn off a VPN on the laptop
- [ ] Real phone: turn on developer options and USB debugging; test on a real phone before every handover build

### 4. Permissions on a test phone

- [ ] What the app asks for and where to grant it:
  - Accessibility → Rest For More: the blocking itself (the plugin's accessibility service)
  - Alarms & reminders (exact alarms): so sessions and breaks end on time
  - Notifications: the timer notification and the end-of-session alarm
  - Full-screen alarm when a session ends (`USE_FULL_SCREEN_INTENT`). Check: does the app ask for it, or is it granted automatically on your test phone?
- [ ] No usage access or "display over other apps" is needed. Check this is still true
- [ ] What happens when one is missing or revoked (the banner and dialogs in `widgets/focus/`)

### 5. Debug helpers

- [ ] The debug screens were removed in `Cleanup-Sylvio-13-DebugScreens`. Check that nothing debug-only is left, or list what is and how to open it
