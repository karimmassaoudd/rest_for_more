# Secrets and config

Every key the project uses: where it comes from, whether it's secret, and where it goes. Set-up steps for each service are in `supabase.md`, `google-sign-in.md` and `clerk.md`.

## The keys

### In the app (`env.json`)

These four are built into the app, so anyone could read them from the APK. That's expected: they only identify the project. What protects the data is Clerk's login and the row-level security on the `backups` table.

| Key in `env.json`         | What it looks like                          | Where you get it                                       | Without it                                                     |
| ------------------------- | ------------------------------------------- | ------------------------------------------------------ | -------------------------------------------------------------- |
| `CLERK_PUBLISHABLE_KEY`   | `pk_test_…` (dev), `pk_live_…` (production) | Clerk dashboard, API keys                              | The account screens show "Try again"; the app works as a guest |
| `GOOGLE_SERVER_CLIENT_ID` | `….apps.googleusercontent.com`              | Google Cloud, the **Web** client (not the Android one) | No "Continue with Google" button; email login still works      |
| `SUPABASE_URL`            | `https://….supabase.co`                     | Supabase, project settings                             | Backup is off; everything else works                           |
| `SUPABASE_ANON_KEY`       | `sb_publishable_…`                          | Supabase, API keys: the **publishable** key            | Backup is off; everything else works                           |

`SUPABASE_ANON_KEY` holds the new publishable key; the name stayed from Supabase's old "anon key".

### On the servers only

These must never be in the app, the repo, `env.json`, Teams, screenshots or these docs.

| Secret                    | What it looks like                      | Where it lives                                                            | Used for                                          |
| ------------------------- | --------------------------------------- | ------------------------------------------------------------------------- | ------------------------------------------------- |
| Clerk secret key          | `sk_test_…` / `sk_live_…`               | Supabase, Edge Function secret `CLERK_SECRET_KEY`                         | `delete-account` checks the user and deletes them |
| Google Web client secret  | `GOCSPX-…`                              | Clerk, the Google SSO connection                                          | Clerk accepting Google sign-ins                   |
| Supabase service-role key | `sb_secret_…` or old `service_role` JWT | Nowhere: Supabase gives it to the function as `SUPABASE_SERVICE_ROLE_KEY` | `delete-account` deleting the backup row          |

## `env.json`

1. Copy `env.example.json` to `env.json` in the project root (same folder as `pubspec.yaml`).
2. Fill in the four values from the table above.
3. Run with the **"Rest For More"** launch config in VS Code, or `flutter run --dart-define-from-file=env.json`. The other launch config doesn't load `env.json`.
4. The values are built in when the app compiles. After changing `env.json`, stop the app and run it again; hot reload and hot restart don't pick them up.

`env.example.json` shows what each value looks like. JSON can't hold comments, so this page is its explanation.

**Why `env.json` isn't in git**, even though its values aren't secret: every developer and every build can need different values (your own test projects, the client's development keys, the production keys). Keeping it out of git means a test build never ships with production keys by accident, or the other way round.

**Production builds:** if you keep a second file for production keys (for example `env.production.json`), add it to `.gitignore` first. Right now `.gitignore` only covers `env.json`. Then build with `flutter build apk --release --dart-define-from-file=env.production.json`.

## Keystores

- `android/app/debug.keystore` **is** in git, on purpose. It only signs debug builds (standard password `android`), and because everyone uses the same one, its SHA-1 in Google Cloud makes Google sign-in work on every laptop.
- A **release** keystore and `android/key.properties`
