# Clerk (login)

How login works with Clerk, how to create your own Clerk app, and how to take it to production.

**Order:** Clerk and Google need each other's values. Do steps 1–3 here, then `google-sign-in.md` section 3, then come back for steps 4–7. Supabase (`supabase.md`) comes last.

## 1. How the app uses Clerk

Clerk handles:

- creating accounts, with a 6-digit code sent by email;
- logging in, including an extra email code on a new device;
- forgotten passwords;
- Continue with Google;
- staying logged in.

The app only holds the **publishable key**.

- **Guests never use Clerk.** Everything except backup works without an account.
- **Clerk starts in the background,** so a slow or missing connection never blocks Home, the timer or routines. Only the account screens wait for it. If it can't start, they show a calm message with **Try again** (`ClerkGate`).
- **The screens are our own,** not Clerk's ready-made ones. They call Clerk through `AuthFlow`.
- **Delete account** doesn't go through Clerk from the phone: the Supabase function `delete-account` deletes the user with the secret key (see `supabase.md`).

Code:

| File                                  | What it does                                                              |
| ------------------------------------- | ------------------------------------------------------------------------- |
| `lib/services/auth/auth_service.dart` | Starts Clerk with the key from `env.json`                                 |
| `lib/services/auth/auth_flow.dart`    | Every Clerk call: sign up, log in, codes, password reset, Google, log out |
| `lib/services/auth/auth_errors.dart`  | Turns Clerk errors into messages under the right field                    |
| `lib/screens/auth/`                   | The five account screens                                                  |
| `lib/widgets/auth/clerk_gate.dart`    | The "Try again" screen while Clerk isn't ready                            |

Packages: `clerk_flutter` and `clerk_auth`, both pinned to `0.0.18-beta` (see section 5).

## 2. Our settings (for reference)

Our app is a **Development** instance on a `clerk.accounts.dev` domain, on Clerk's free **Hobby** plan, in the team's Clerk workspace. Checked on 16 Dec 2026.

| Where in Clerk                                            | Setting                                                                                                                                     | Why                                                                                                              |
| --------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| User & authentication → **Email**                         | Sign-up with email on; require email address on; **verify at sign-up with an email verification code** (not a link)                         | The app's "Check your email" screen                                                                              |
|                                                           | Sign-in with email on; sign-in with an email verification code on; email verification link off                                              | Clerk's defaults; the app only uses password log-in                                                              |
| User & authentication → **Password**                      | Sign-up with password on; **minimum length 8**; reject compromised passwords **on**; enforce strength off; no extra rules                   | Matches the app's "at least 8 characters" check                                                                  |
|                                                           | **Device Trust** on: a new device needs an extra email code                                                                                 | The app shows the code screen for it                                                                             |
| User & authentication → **User model**                    | First and last name **on**, "Require first and last name" **off**                                                                           | The app sends the one "Name" field as first + last name                                                          |
|                                                           | Allow users to delete their account on; allow users to change their email on                                                                | Defaults. Deleting goes through the Supabase function, which doesn't need this setting                           |
| SSO connections → **Google**                              | Enabled for sign-up and sign-in; **use custom credentials** on                                                                              | Needed for sign-in with the phone's account picker                                                               |
|                                                           | Block email subaddresses on (Google addresses with a `+` can't sign in through Google)                                                      | Clerk's default                                                                                                  |
|                                                           | Email sync: **Add to the user** (a Google email that matches an account logs into that account)                                             | Clerk's default                                                                                                  |
|                                                           | Scopes: `openid`, `userinfo.email`, `userinfo.profile`; always show account selector on                                                     | Only basic sign-in data                                                                                          |
| Configure → Developer → **Native applications** → Android | Namespace "Rest For More - Android", package `com.restformore.app`, the shared SHA-256 (shows as `BE:C…1:E2`), minimum version code not set | Lets Clerk accept sign-ins from our Android app                                                                  |
|                                                           | "Allowlist for mobile SSO redirect" and "Android app configuration" (Digital Asset Links, Frontend API): nothing set                        | The app signs in with Google's ID token, so it never uses a redirect. Passkeys and password autofill aren't used |
| Supabase setup page                                       | Development instance: **Enabled**                                                                                                           | Clerk's tokens work in Supabase                                                                                  |
| Email templates, sessions                                 | Clerk's defaults                                                                                                                            |                                                                                                                  |

## 3. Create your own Clerk app (development)

### Step 1. Create the application

1. Go to [dashboard.clerk.com](https://dashboard.clerk.com) and make an account.
2. **Create application**: name `Rest For More`. Turn on **Email** and **Google**; leave phone, username and other providers off. Choose **Consumer** if asked. Click **Create application**.
3. Clerk opens a quick-start guide. **Skip it**: it has no Flutter option and its commands set up a different SDK.

### Step 2. Settings

- **Email** tab: require email address on; verify at sign-up with an **email verification code** (untick the link option).
- **Password** tab: sign-up with password on. Click **Update password requirements**: set the **minimum length to 8** and keep **reject compromised passwords** on. Clerk recommends 15; we use 8 to match the app's check.
- **Password** tab, under the switches: check that **Device Trust** is enabled.
- **User model** tab: first and last name on, "Require first and last name" **off**.

Dashboard changes apply straight away; you don't need to rebuild the app for them.

### Step 3. Start the Google connection

1. **Configure** → **SSO connections** → **Google** (or **Add connection** → **For all users** → **Google**).
2. Turn on **Enable for sign-up and sign-in** and **Use custom credentials**.
3. Copy the **Authorized Redirect URI**. Leave this tab open; it can't save yet.
4. Now do `google-sign-in.md` section 3, then come back.

### Step 4. Finish the Google connection

Back in the Google connection: paste the **Web** client's **Client ID** and **Client secret** → **Save**.

### Step 5. Native applications → Android

1. In the Clerk dashboard, go to **Configure** → **Developer** → **Native applications** → **Android** tab.
2. Click **Add Android app** and fill in:
   - **Namespace / name:** for example "Rest For More - Android"
   - **Package name:** `com.restformore.app` (or the new package name, see `android-release.md`)
   - **SHA-256 fingerprint:** the SHA-256 of the key that signs the app (the shared debug key for development; see `google-sign-in.md` for how to get it)
   - **Minimum version code:** leave empty
3. Save. The row now shows the package name and a shortened fingerprint (the first and last characters).
4. You can leave the rest of the page empty: "Allowlist for mobile SSO redirect" and the "Android app configuration" box (Digital Asset Links, Frontend API). They're for redirect-based sign-in, passkeys and password autofill, which the app doesn't use.

In the production instance, add the app again with the SHA-256 of the **release** key. If you publish through Google Play, use the SHA-256 shown under **Play Console** → **Test and release** → **App integrity** → **App signing key certificate**.

### Step 6. Keys

**Configure** → **API keys**:

- **Publishable key** (`pk_test_…`) → `env.json` as `CLERK_PUBLISHABLE_KEY`.
- **Secret key** (`sk_test_…`) → **only** into Supabase as the Edge Function secret `CLERK_SECRET_KEY` (`supabase.md`, step 4). Never in the app, `env.json`, git, Teams or a screenshot.

Next: `supabase.md` (it starts with Clerk's Supabase integration).

### Step 7. Test

Stop the app and run it again, then:

| Test                   | Expected                                                          |
| ---------------------- | ----------------------------------------------------------------- |
| Create account         | A 6-digit code arrives by email; after entering it you're on Home |
| Wrong code             | "Wrong code, try again" under the code                            |
| Log out, log in        | Back on Home                                                      |
| Log in on a new device | Clerk may ask for an email code first (Device Trust)              |
| Forgot password        | Reset code by email, new password, then logged in                 |
| Continue with Google   | See `google-sign-in.md`, step 7                                   |
| Delete account         | See `supabase.md`, section 3                                      |
| Start offline          | Home, timer and routines work; account screens show **Try again** |

**Test accounts without real email:** an address with `+clerk_test` in it (for example `you+clerk_test1@gmail.com`) gets no email in a development instance; the code is always `424242`.

## 4. Going live (production instance)

The development instance is for testing. Real users need a **production** instance.

1. **You need a domain** you own and can add DNS records to, for example `restformore.nl`.
2. **Create the production instance.** At the top of the dashboard, switch from Development to **Production** → **Create production instance** → choose to **copy the development settings** → enter the domain.
3. **DNS.** Add the DNS records Clerk shows at your domain provider. When they're found, click **Deploy certificates**.
4. **Redo what doesn't copy over.** SSO connections and integrations are not copied for security reasons:
   - **Google:** production must use your own credentials. Use the production Google project's Web client (`google-sign-in.md` section 4), and make sure that Google project is **In production**.
   - **Supabase:** activate the integration for the production instance and connect it to the production Supabase project (`supabase.md` section 4).
   - **Native applications:** check the Android app is there. Add the **release** key's SHA-256, and the Play App Signing one if the app is on Google Play.
5. **New keys.**
   - The production publishable key (`pk_live_…`) goes in the production `env` file.
   - The production secret key (`sk_live_…`) becomes `CLERK_SECRET_KEY` in the production Supabase project.
6. **No users carry over.** Production starts empty; development test accounts stay in development.
7. **Plan and pricing.** Check Clerk's pricing page for how many monthly users the free plan allows in production, and whether any setting we use needs a paid plan.
8. **Test.** Build a release version with the production keys and test it on a real phone (section 3, step 7).

## 5. Maintenance

- **Beta packages.** `clerk_flutter` and `clerk_auth` are beta packages, pinned to `0.0.18-beta` in `pubspec.yaml`. To update:
  - always keep both on the same version, and read their changelog first;
  - the calls the app uses (`attemptSignUp`, `attemptSignIn`, `idTokenSignIn`) can change between versions;
  - after updating, run every test in section 3, step 7.
- **Team access:** in the dashboard, invite people to the workspace (or organization) so the app isn't tied to one person.
- **Our own Clerk app** only holds team test accounts. Keep it until the clients' app works, then delete it: application → **Settings** → **Delete application**.
