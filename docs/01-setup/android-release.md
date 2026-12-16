# Android: build and release

How to build an installable version of the app, and what it would take to publish it on Google Play. The app is **not** on Google Play; nothing in section 5 has been done.

## 1. What we hand over

| What         | Value                                                                           |
| ------------ | ------------------------------------------------------------------------------- |
| Package name | `com.restformore.app` (`applicationId` in `android/app/build.gradle.kts`)       |
| Version      | `1.0.0+1` (`version` in `pubspec.yaml`: version name `1.0.0`, version code `1`) |
| Signed with  | The shared **debug** key from the repo (`android/app/debug.keystore`)           |
| Keys inside  | Our **development** Clerk, Google and Supabase setup (`env.json`)               |
| Platforms    | Android only. The iOS side of the blocking plugin was never finished            |

**Decisions we kept as they are (16 Dec 2026):**

- **Package name `com.restformore.app`.** It's the ID from the clients' original code. The clients' technology brief asks every team for its own ID, so two teams' versions can't overwrite each other on one phone. We kept it; if the clients want another one, see section 3.
- **Kotlin namespace `com.example.flutter_application_rest_for_more`.** Only used inside the code, users never see it. Renaming it touches the Kotlin package folders, so we left it.
- **Release builds are signed with the debug key.** Fine for installing by hand, **not allowed on Google Play**. Section 4 explains how to switch to a real release key.

## 2. Install the APK on a phone

1. Build it (section 3), or use the APK we handed over.
2. Copy `app-release.apk` to the phone, or with the phone connected by USB:

   ```
   adb install build\app\outputs\flutter-apk\app-release.apk
   ```

3. Opening the file on the phone: Android asks to **allow installing unknown apps** for the app you opened it with (Files, Chrome, …). Allow it once.
4. Open Rest For More and allow what it asks for. If the Accessibility switch is greyed out ("Restricted setting"), see `local-development.md`, section 4.

A phone that has a debug build from `flutter run` can install this APK over it, because both are signed with the same shared key. The data on the phone stays.

## 3. Build a release version yourself

1. **Check before every build:**
   - **Version** in `pubspec.yaml`: raise both parts for every build you hand out, for example `1.0.1+2`. The number after `+` (version code) must always go up; Android refuses to install a lower one over a higher one.
   - **App name:** `android:label` in `android/app/src/main/AndroidManifest.xml` ("Rest For More").
   - **Icon:** only after changing the logo, run `dart run flutter_launcher_icons` (settings in `pubspec.yaml`).
   - **Keys:** `env.json` holds the keys this build gets. For a production build, use the production values (`secrets-and-config.md`).
2. **Build:**

   ```
   flutter build apk --release --dart-define-from-file=env.json
   ```

   The file is `build\app\outputs\flutter-apk\app-release.apk`. For Google Play you build an App Bundle instead:

   ```
   flutter build appbundle --release --dart-define-from-file=env.json
   ```

   That gives `build\app\outputs\bundle\release\app-release.aab`, which only Google Play can install.

3. **Test the release build on a real phone,** not only the emulator. Release builds are optimised and shrunk, so something that works with `flutter run` can still break here:

   | Test                             | Expected                                                                     |
   | -------------------------------- | ---------------------------------------------------------------------------- |
   | Create account, log in, log out  | As in `clerk.md`, step 7                                                     |
   | Continue with Google             | Works (needs the SHA-1 of the key this build is signed with in Google Cloud) |
   | Focus session with blocked apps  | A blocked app shows the block screen; it unblocks at the end                 |
   | Morning routine with blocking    | Apps unblock at the end time, also with the app closed                       |
   | Back up now, then Delete account | As in `supabase.md`, section 3                                               |

**If the clients want another package name:** change `applicationId` in `android/app/build.gradle.kts`, then register the new name in Google Cloud (new Android client, `google-sign-in.md` step 5) and in Clerk (Native applications, `clerk.md` step 5). Android sees it as a different app: it installs next to the old one, and the old one's data doesn't move over.

## 4. Your own release key (needed for Google Play)

Do this once, on one laptop, and keep the key safe: **if you lose it, you can't update a published app.** With Play App Signing (section 5) Google keeps the real signing key and yours becomes an "upload key", which Google can reset if lost.

1. **Make the key** (PowerShell; Java from Android Studio, see `local-development.md`):

   ```powershell
   keytool -genkey -v -keystore $env:USERPROFILE\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

   Choose a strong password and store it, with the `.jks` file, in a password manager or another safe place the clients control. **Never in the repo.**

2. **Make `android/key.properties`** (already in `.gitignore`, never commit it):

   ```properties
   storePassword=<the password>
   keyPassword=<the password>
   keyAlias=upload
   storeFile=C:\\Users\\<you>\\upload-keystore.jks
   ```

3. **Use it for release builds** in `android/app/build.gradle.kts`:

   ```kotlin
   import java.io.FileInputStream
   import java.util.Properties

   val keystoreProperties = Properties()
   val keystorePropertiesFile = rootProject.file("key.properties")
   if (keystorePropertiesFile.exists()) {
       keystoreProperties.load(FileInputStream(keystorePropertiesFile))
   }
   ```

   Put the lines above at the top of the file. Then add a `release` entry under the existing `debug` one in `signingConfigs`, and point `buildTypes.release` at it:

   ```kotlin
   signingConfigs {
       getByName("debug") { /* stays as it is */ }
       create("release") {
           keyAlias = keystoreProperties["keyAlias"] as String
           keyPassword = keystoreProperties["keyPassword"] as String
           storeFile = keystoreProperties["storeFile"]?.let { file(it) }
           storePassword = keystoreProperties["storePassword"] as String
       }
   }

   buildTypes {
       release {
           signingConfig = signingConfigs.getByName("release")
       }
   }
   ```

4. **Register the new key's fingerprints:**

   ```powershell
   keytool -list -v -keystore $env:USERPROFILE\upload-keystore.jks -alias upload
   ```

   - **SHA-1** → a new Android client in Google Cloud (`google-sign-in.md`, step 5).
   - **SHA-256** → Clerk, Native applications (`clerk.md`, step 5).

   On Google Play, also register the **app signing key** fingerprints from **Play Console** → **Test and release** → **App integrity**: that's the key users' phones actually see.

A build signed with the release key can't install over one signed with the debug key. Uninstall the old one first (this deletes the data on the phone).

## 5. What publishing on Google Play would take (not done)

Checked on 16 Dec 2026. Google changes these rules often; check each point again before you start.

### Account

- **Play Console developer account**, one-time fee.
- A **personal** account created after 13 Nov 2023 must first run a **closed test with at least 12 testers, opted in for 14 days in a row**, before it can apply for production. An **organisation** account (needs a registered business) skips this.

### Technical requirements

- **Target API level.** Since 31 Aug 2026, new apps must target **Android 16 (API 36)** or higher. `targetSdk` comes from the Flutter version (`flutter.targetSdkVersion`). To check: Android Studio → **Build** → **Analyze APK** → open the APK → `AndroidManifest.xml` → `targetSdkVersion`.
- **App Bundle** (`.aab`) instead of an APK, and **Play App Signing** (on by default).
- **Production keys** in the store build: Clerk production instance, Google project **In production**, production Supabase project (see `clerk.md`, `google-sign-in.md` and `supabase.md`, "Going live").

### Sensitive permissions: the biggest risk

Each of these needs a declaration in Play Console (**App content**), and Google can reject the app over any of them.

| Permission                | Where          | What Google asks                                                                                                                                                                                                | Our situation                                                                                                                                                      |
| ------------------------- | -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Accessibility service** | Plugin         | Declaration + a short video showing the app being opened, the service being turned on and being used. Apps that aren't for people with disabilities must also show a clear explanation in the app before asking | The blocking depends on it completely. The app already explains it before opening the settings page; check that screen meets Google's "prominent disclosure" rules |
| `QUERY_ALL_PACKAGES`      | Plugin         | Only allowed when the app's core purpose needs to see all installed apps, and no narrower way works                                                                                                             | Used for the list of apps to block. Check whether a `<queries>` entry for launcher apps (apps with an icon) is enough instead                                      |
| `USE_FULL_SCREEN_INTENT`  | App            | Declaration. Only calling and alarm apps get it by default; Google Play switches it off at install for other apps                                                                                               | Only the end alarm uses it. Without it, the alarm shows as a normal notification. Either ask the user for it in the app (the app never asks now) or remove it      |
| `SCHEDULE_EXACT_ALARM`    | App and plugin | Not granted by default since Android 14; the user must allow it                                                                                                                                                 | The app already asks for it ("Alarms & reminders")                                                                                                                 |

### Store listing and policies

- **Store listing:** name, short and long description, screenshots, icon, feature graphic.
- **Privacy policy URL** on a public web page (draft: `../legal/privacy-policy-draft.md`).
- **Data safety form:** what the app collects and sends. At least: email and name (Clerk), and the backup in Supabase (focus sessions, routines and focus profiles, which include the package names of blocked apps). See `../04-data/privacy-data-inventory.md`.
- **Account deletion:** the app lets users delete their account in the app; Google Play also asks for a **web link** where users can request deletion without the app.
- **Content rating** questionnaire, target audience, and a support email.
