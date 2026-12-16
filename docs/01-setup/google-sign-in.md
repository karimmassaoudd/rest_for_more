# Google sign-in (Google Cloud Console)

How "Continue with Google" works, how to set it up in your own Google Cloud project, and how to move it from testing to production. The app is Android only, so there is no iOS client.

**Order:** Clerk and Google need each other's values, so you switch between them once:

1. `clerk.md` steps 1–3: create the Clerk app and copy Clerk's redirect URI.
2. This page, section 3: the Google project and its two clients.
3. Back to `clerk.md` steps 4–5: paste the Google values into Clerk.

## 1. How it works

1. The app opens Google's own account picker on the phone (the `google_sign_in` package). There's no browser and no redirect back into the app.
2. Google returns an **ID token** that is made for our **Web client ID**.
3. The app passes the token to Clerk (`idTokenSignIn`). Clerk logs the user in, or creates the account if it's new.
4. If the Google email already belongs to a Clerk account made with email and password, Clerk links them into one account.

For this to work, three things have to match:

| Where                                    | What                                                                                      |
| ---------------------------------------- | ----------------------------------------------------------------------------------------- |
| Google Cloud: **Web** client             | Its client ID is in `env.json` (`GOOGLE_SERVER_CLIENT_ID`) and, with its secret, in Clerk |
| Google Cloud: **Android** client         | Package name `com.restformore.app` + **SHA-1** of the key the app is signed with          |
| Clerk: **Native applications** → Android | Same package name + **SHA-256** of the same key                                           |

Code: `signInWithGoogle()` in `lib/services/auth/auth_flow.dart`; the key in `lib/services/auth/auth_service.dart`; the button in `lib/widgets/auth/auth_widgets.dart`, shown on the log-in and create-account screens. The button only shows on Android and only when `GOOGLE_SERVER_CLIENT_ID` is set (`googleAvailable`).

### The signing key and its fingerprints

Every debug build is signed with the shared key in the repo, `android/app/debug.keystore`, so these fingerprints are the same on every laptop. They're not secret.

| Fingerprint | Value                                                                                             | Goes in                    |
| ----------- | ------------------------------------------------------------------------------------------------- | -------------------------- |
| SHA-1       | `2C:8C:01:13:05:88:90:83:78:4D:C5:2E:AD:E8:9F:99:60:C1:F4:A9`                                     | Google: Android client     |
| SHA-256     | `BE:CB:20:0A:9E:A3:8B:1D:B0:41:D7:23:62:AF:A9:57:CF:60:44:76:4E:5D:76:4F:06:BC:E8:91:BF:77:81:E2` | Clerk: Native applications |

To check them yourself, in PowerShell from the `android/` folder:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"   # only if Java isn't found
.\gradlew signingReport
```

Look in the `:app` → `Variant: debug` block for **SHA1** and **SHA-256**. If `JAVA_HOME` is wrong, `flutter doctor -v` shows Android Studio's Java path under "Android toolchain".

A **release** key has different fingerprints; see section 4.

## 2. Our setup (for reference)

Checked on 16 Dec 2026.

| Page in Google Auth Platform | Ours                                                                                                                                                   |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Project                      | "Rest For More" (`rest-for-more-515919`), in Sylvio's Google account, no billing                                                                       |
| Audience                     | User type **External**, publishing status **Testing**                                                                                                  |
| Test users                   | One: Sylvio's account                                                                                                                                  |
| Branding                     | App name and support/contact email filled in; no logo, home page, privacy policy or terms; authorised domain `accounts.dev` (for Clerk's redirect URI) |
| Data access                  | Nothing listed. The basic sign-in scopes don't have to be added here                                                                                   |
| Clients                      | "Web application" (Web, used by Clerk) and "Android debug – Sylvio" (`com.restformore.app` + the shared SHA-1), both made on 26 Nov 2026               |

## 3. Set up your own project (testing)

Google moves these pages around now and then. Everything below is under **Google Auth Platform**: type it in the search bar at the top, or go to ☰ → **APIs & Services** → **OAuth consent screen**.

### Step 1. Project

1. Go to [console.cloud.google.com](https://console.cloud.google.com). You don't need billing or the free trial; sign-in is free.
2. Project picker (top left) → **New project** → name `Rest For More` → **Create**.
3. Select the new project in the picker. Check that its name shows at the top before you go on.

### Step 2. Consent screen

1. **Google Auth Platform** → **Get started**.
2. **App name:** `Rest For More`. **User support email:** your email.
3. **Audience:** **External**.
4. **Contact information:** your email. Accept the policy → **Create**.

You don't need to add anything under **Data access**: Continue with Google only uses the basic scopes (`openid`, email, profile), which don't have to be listed.

### Step 3. Test users

**Audience** → **Test users** → **Add users** → the Google accounts you'll test with → **Save**.

### Step 4. Web client (for Clerk)

1. Have Clerk's **Authorized Redirect URI** ready (`clerk.md`, step 3).
2. **Clients** → **Create client** → type **Web application**, any name, for example `Clerk`.
3. Leave **Authorised JavaScript origins** empty. Under **Authorised redirect URIs**, add Clerk's URI.
4. **Create**. Copy the **Client ID** and the **Client secret** now, or download the JSON. Google may not show the secret again.

If Google says the redirect URI's domain isn't authorised: **Branding** → **Authorised domains** → **Add domain** → `accounts.dev` (Clerk's development domain) → **Save**. In production this becomes your own domain.

### Step 5. Android client

1. **Clients** → **Create client** → type **Android**, name `Android debug (shared key)`.
2. **Package name:** `com.restformore.app` (the `applicationId` in `android/app/build.gradle.kts`).
3. **SHA-1 certificate fingerprint:** the SHA-1 from section 1.
4. **Create**. Nothing to copy; it only has to exist so Google trusts the app.

### Step 6. Hand the values over

- **Web client ID + secret** → Clerk, Google connection (`clerk.md`, step 4). The secret goes **only** there.
- **Web client ID** → `env.json` as `GOOGLE_SERVER_CLIENT_ID`.
- **SHA-256** → Clerk, Native applications (`clerk.md`, step 5).

Then stop the app and run it again.

### Step 7. Test

On an emulator and on a real Android phone:

| Test                                           | Expected                                                          |
| ---------------------------------------------- | ----------------------------------------------------------------- |
| New Google account                             | Lands on Home; the user appears in **Clerk → Users**              |
| Same account again                             | Logs in, no new user in Clerk                                     |
| Google email that already has an email account | Logs into that same account                                       |
| Close the account picker                       | Back on the screen, no error, nothing happens                     |
| Account that isn't a test user                 | See section 4: it works with a "testing" warning, or it's blocked |

**If sign-in fails right after you pick an account,** something doesn't match. Usually it's one of these:

- the package name or SHA-1 in the Android client;
- the SHA-256 in Clerk;
- `GOOGLE_SERVER_CLIENT_ID` isn't the Web client that's in Clerk.

### If the package name changes

Update the Android client here **and** the Android app in Clerk's Native applications. See `android-release.md` for the package name decision.

## 4. Going live

- **Testing vs production.**
  - The console (Audience → OAuth user cap) says that while the app is in Testing, only test users can sign in, up to 100 over the app's lifetime.
  - Google's documentation (checked December 2026) mentions an exception for apps that only ask for the basic sign-in scopes: any account could sign in, after a "testing" warning.
  - Test it with an account that isn't on the list. Until you know, add every tester under **Audience** → **Test users**.
- **Use a separate project for production** (or switch this one over, and write down which).
- **Branding:**
  - Fill in the logo, app home page, privacy policy link and terms link.
  - Add an authorised domain that you own (pages on your domain; see `../legal/`).
  - Showing the app's name and logo on Google's screen needs **brand verification**. Google usually checks it automatically in a few minutes; a manual review takes about 2–3 business days.
- **Release key.** Add an Android client with the SHA-1 of the **release** key (see `android-release.md`). Today release builds are still signed with the debug key, so this only changes once a real release key exists. If the app goes on Google Play with Play App Signing, also add the SHA-1 that Play Console shows.
- **Publish.** **Audience** → **Publish app**. The button stays greyed out until the **Branding** page is complete. With only the basic scopes, no scope review is needed; check what Google asks for at that moment.
- **Hand the values over.** The production Web client ID and secret go into the Clerk **production** instance; the ID goes into the production `env` file.
- **Test.** Test the release build on a real phone, with an account that was never a test user.

## 5. Maintenance

- **Team access:** ☰ → **IAM & Admin** → **IAM** → **Grant access** → the person's Google account, with role **Owner** (or **Editor**). Make sure at least two people own the project.
- **Our own project** only serves the team's test builds. Keep it until the clients' project works, then shut it down: ☰ → **IAM & Admin** → **Settings** → **Shut down**.
