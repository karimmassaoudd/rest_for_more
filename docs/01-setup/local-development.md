# Local development

How to get the app running on your own laptop, on an emulator and on a real Android phone. The app is Android only.

## 1. Install

- **Flutter** (stable channel) with **Dart 3.13.2 or newer** (`sdk: ^3.13.2` in `pubspec.yaml`). Check with `flutter --version`.
- **Android Studio** with the Android SDK. The Android build uses **Java 17**; the Java that comes with Android Studio works.
- **VS Code** with the Flutter extension (optional, but the project has a launch config for it).
- Run `flutter doctor`. The Android lines must have no errors; Xcode and iOS lines can be ignored.

If Gradle says `JAVA_HOME is not set`, point it at Android Studio's Java for that terminal window:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
```

`flutter doctor -v` shows the right path under "Android toolchain" if yours is different.

## 2. Run it

1. Clone the repo and switch to the branch you build from (see `git-workflow.md`).
2. `flutter pub get`
3. Copy `env.example.json` to `env.json` and fill in the values (see `secrets-and-config.md`).
4. Run with the **"Rest For More"** launch config in VS Code, or:

   ```
   flutter run --dart-define-from-file=env.json
   ```

   The other launch config, "Flutter (lib\main.dart)", doesn't load `env.json`. The app still starts, but as a guest only: the account screens show "Try again" and backup is off.

Good to know:

- **One shared debug key.** Every debug build is signed with `android/app/debug.keystore` from the repo, so Google sign-in works on every laptop without extra setup. If a phone still has a build signed with another key, Android refuses to install over it: uninstall the app once, then run again.
- **Kotlin changes need a full rebuild.** After changing anything in `app_blocker_modified/` or `android/`, stop the app and run it again; hot restart only reloads Dart code.
- **New values in `env.json`** also need a stop and run.
- **Before a pull request:** `flutter analyze` and `flutter test` must both pass.

## 3. Emulator or real phone

**Emulator.** We tested on an emulator with **Android 17 (API 37)**. To see the version of yours, start it and run `flutter devices`.

- Use a system image **with Google Play** (or "Google APIs"), and sign in to a Google account in the emulator's settings, otherwise Continue with Google has no accounts to show.
- **No internet on the emulator** (Clerk shows "Failed host lookup"): toggle airplane mode on and off, or **Device Manager** → ⋮ → **Cold Boot Now**, or turn off a VPN on the laptop.

**Real phone.** Test on a real phone before every handover build; blocking and alarms behave differently on real phones, especially Samsung.

We tested on a Samsung phone with **One UI 9.0 (Android 17)**.

1. **Settings** → **About phone** (Samsung: → **Software information**) → tap **Build number** 7 times.
2. **Settings** → **Developer options** → turn on **USB debugging**.
3. Connect the phone by USB, accept the prompt on the phone, and check it shows up in `flutter devices`.

## 4. Permissions on a test phone

| Permission                                                      | What it's for                                     | Where to find it                                                                                                       | How the app asks                                                         |
| --------------------------------------------------------------- | ------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| **Accessibility** → Rest For More                               | The blocking itself: noticing a blocked app       | Settings → Accessibility → Installed apps → Rest For More                                                              | Explains it, then opens the settings page                                |
| **Alarms & reminders** (exact alarms)                           | Sessions, breaks and routine blocking end on time | Settings → Apps → Special app access → Alarms & reminders                                                              | Explains it, then opens the settings page                                |
| **Notifications**                                               | The countdown notification and the end alarm      | Settings → Apps → Rest For More → Notifications                                                                        | Android's own pop-up                                                     |
| **Full screen notifications** (Samsung: **Full screen alerts**) | The end alarm can show over the lock screen       | Settings → Apps → Special app access → Full screen notifications. On Samsung, search Settings for "full screen alerts" | Doesn't ask. It was on for our test phone (installed with `flutter run`) |
| Installed apps list                                             | The list of apps you can block                    | (none)                                                                                                                 | Granted at install                                                       |

The app shows a warning banner on Home while blocking isn't allowed, and asks again before a session starts.

**Not needed:** usage access, and "display over other apps". The block screen is a normal screen, not an overlay.

**"Nearby devices" on Android 17:** Android lists it under "Allowed to keep app working". The app doesn't use it and doesn't ask for it.

**"Restricted setting" when turning on Accessibility:** if you installed the APK from a file (not with `flutter run`), Android may block the Accessibility switch. Go to **Settings** → **Apps** → **Rest For More** → ⋮ (top right) → **Allow restricted settings**, then try again.

**If blocking stops working** on a real phone: check that Accessibility is still on. Some phones turn it off after an update or to save battery.

**Full screen alerts after a Play Store install:** since Android 14, Google Play only allows this by default for calling and alarm apps. After the app is on Play, check this setting again on a test phone. If it's off, the end alarm only shows as a normal notification. See `android-release.md`.

## 5. Debugging

- **There are no debug screens left** (removed in `Cleanup-Sylvio-13-DebugScreens`). The only debug-only code is a few console messages in `backup_service.dart`.
- **Useful console messages:**
  - `Supabase keys missing in env.json: backup is off.`
  - `Clerk could not start: …`
  - `Automatic backup done`
  - `Last backup: …`
- **Test accounts without real email:** sign up with an address containing `+clerk_test` (for example `you+clerk_test1@gmail.com`); the code is always `424242` in a development Clerk instance. See `clerk.md`.
- **Start fresh:** Profile → **Clear data on this phone**, or uninstall the app.
