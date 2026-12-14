# Google sign-in (Google Cloud Console)

How "Continue with Google" is set up, how the client creates their own Google project, and how they move it from testing to production. Do this before `clerk.md`: Clerk needs the Web client from this guide. The app is Android only, so there is no iOS client.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. How Google sign-in works in the app

- [ ] Short explanation: the app opens Google's own account picker on the phone (`google_sign_in` package), gets a sign-in token from Google, and hands it to Clerk, which logs the user in or creates the account. No browser and no redirect back into the app
- [ ] The app only holds the Web client ID (`GOOGLE_SERVER_CLIENT_ID`); Google puts it in the token, so Clerk knows the token was made for this app
- [ ] Where it is in the code: `signInWithGoogle()` in `lib/services/auth/auth_flow.dart`, the key in `lib/services/auth/auth_service.dart`, and the "Continue with Google" button on the sign-up and log-in screens. The button only shows on Android and only when the key is set (`googleAvailable`)
- [ ] Our current setup, for reference: our own Google project, publishing status Testing

### 2. What we set up (check each one in our Google Cloud project)

- [ ] Consent screen fields we filled in
- [ ] OAuth clients: one Web client, and one Android client (package name `com.restformore.app` + SHA-1 of the shared `android/app/debug.keystore`). Check there are no others left over
- [ ] Scopes: only openid, email and profile
- [ ] Test users we added

### 3. Create a new Google project (testing)

- [ ] Make a project in Google Cloud Console ("Rest For More")
- [ ] Consent screen: app name, support email, user type External, publishing status Testing
- [ ] Add their test users. In Testing, only listed users can sign in (max 100), and their sign-in expires after 7 days
- [ ] Web client (for Clerk)
- [ ] Android client: the package name (`applicationId` in `android/app/build.gradle.kts`) + SHA-1 of `android/app/debug.keystore`. Get it with `gradlew signingReport` in the `android/` folder. Because everyone signs debug builds with this one keystore from the repo, one Android client covers every laptop
- [ ] If the package name changes (see `android-release.md`), update the Android client too
- [ ] Web client ID and secret go into Clerk (see `clerk.md`); the Web client ID also goes in `env.json` as `GOOGLE_SERVER_CLIENT_ID`
- [ ] Full rebuild, then test "Continue with Google" on an emulator and a real Android phone: new user, returning user, cancel
- [ ] Screenshot of each step, with no client secret visible

### 4. Going live (In production)

- [ ] Why: in Testing, strangers can't use Google sign-in, or only behind a warning screen
- [ ] Google recommends a separate project for production: either a second project, or this one switched over. Decide and write it down
- [ ] Consent screen complete: logo, homepage, privacy policy link, terms link, authorised domain they own (pages on their domain, see `../legal/`)
- [ ] Android client with the SHA-1 of the **release** keystore (see `android-release.md`). Today release builds are still signed with the debug key, so this only changes once a real release key exists. If the app is ever on Google Play with Play App Signing, add that key's SHA-1 from Play Console too
- [ ] Set publishing status to **In production**. With only basic scopes, no Google review is needed. Check what Google asks for at that moment
- [ ] Put the production Web client ID and secret into the Clerk **production** instance, and the ID into `env.json` for release builds
- [ ] Release build tested on a real phone with an account that was never a test user

### 5. Maintenance

- [ ] Who owns the Google project, and how to add or remove team members
- [ ] What happens to our own Google project after the handover (delete it, or keep it until the client's works)
