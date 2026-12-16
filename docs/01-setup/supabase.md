# Supabase (cloud backup)

How to set up the backend in a new, empty Supabase project. Everything Supabase needs is in the `supabase/` folder in the repo root:

- `setup.sql`: the `backups` table and its rules.
- `functions/delete-account/index.ts`: deletes the Clerk account and its backup together.

**Order:** do `google-sign-in.md` and `clerk.md` first. Step 2 below needs your Clerk app.

## 1. How the app uses Supabase

Supabase is **only** used for backups. Login stays with Clerk.

| What                                  | Where it lives                                                                    |
| ------------------------------------- | --------------------------------------------------------------------------------- |
| The account (name, email, login)      | Clerk                                                                             |
| Routines, profiles, history, settings | On the phone (`LocalSaveFile.json` and SharedPreferences), always                 |
| A copy of that phone data             | Supabase: one row per logged-in user in the `backups` table, as one JSON (`data`) |

- **Every request carries the user's Clerk session token.** Supabase checks it (third-party auth), and the rules on `backups` only let a user read and change the row whose `user_id` is their own Clerk user ID. Guests have no token, so they can't reach anything.
- **Delete account** calls the Edge Function `delete-account`. It checks the token, deletes the Clerk user with the Clerk secret key, then deletes the backup row. If the Clerk part fails, nothing is deleted and the app shows an error.
- **Without Supabase keys** the app works as normal; only backup is off.

Code: `lib/services/backup/` (`supabase_connection.dart` connects, `backup_service.dart` backs up, restores and deletes, `backup_payload.dart` is what one backup holds). The restore offer after logging in is `lib/widgets/backup/restore_offer_listener.dart`.

## 2. Set it up from zero (about 20 minutes)

### Step 1. Create the project

1. Go to [supabase.com](https://supabase.com), sign in, and click **New project**. If you don't have an organization yet, create one first (the free plan is fine for testing).
2. Fill in:
   - **Name:** `Rest For More`
   - **Database password:** click **Generate** and save it in a password manager. The app never uses it.
   - **Region:** an EU region, for example **Frankfurt**, so user data stays in the EU.
3. Under the security options:
   - **Enable Data API:** on. The app reaches the table through it.
   - **Automatically expose new tables** (or "Grant API access to new tables"): **off**. `setup.sql` gives access to `backups` itself.
   - **Enable RLS on new tables automatically:** on.
4. Click **Create new project** and wait a minute or two.

### Step 2. Let Supabase trust Clerk

1. In the Clerk dashboard, open the Supabase setup page: [dashboard.clerk.com/setup/supabase](https://dashboard.clerk.com/setup/supabase).
2. Pick your application and the **Development** instance (the one whose publishable key starts with `pk_test_`).
3. Click **Activate Supabase integration**. A **Clerk domain** appears, like `something-12.clerk.accounts.dev`. Copy it.
4. In Supabase: **Authentication** → **Sign In / Providers** → **Third-party auth** → **Add provider** → **Clerk**.
5. Paste the Clerk domain and click **Create connection**.

### Step 3. Create the table

1. Supabase → **SQL Editor** → **New query**.
2. Paste the whole of `supabase/setup.sql` and click **Run**. You should see "Success. No rows returned".
3. Check: **Table Editor** shows a `backups` table marked as RLS enabled.

`setup.sql` creates the table, turns on row-level security, adds the four rules (read, insert, update, delete your own row), and gives the delete function the access it needs.

### Step 4. Add the Clerk secret key

1. Clerk dashboard → **Configure** → **API keys** → copy the **Secret key** (`sk_test_…`).
2. Supabase → **Edge Functions** → **Secrets** → **Add new secret**:
   - Name: `CLERK_SECRET_KEY`
   - Value: the `sk_test_…` key
3. Save.

This key goes **only** here. Never in the app, `env.json`, git, Teams or a screenshot. Supabase gives the function `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` by itself; you don't add those.

### Step 5. Deploy the delete-account function

**In the dashboard (easiest):**

1. Supabase → **Edge Functions** → **Deploy a new function** → **Via Editor**.
2. Name it exactly `delete-account`. The app calls it by this name.
3. Replace all the code with the contents of `supabase/functions/delete-account/index.ts` and click **Deploy**.

**Or with the Supabase CLI**, from the repo root: `supabase login`, `supabase link`, then `supabase functions deploy delete-account --no-verify-jwt`.

### Step 6. Turn off "Verify JWT" for the function

Open `delete-account` → its **Details** (or settings) → turn **off** the JWT verification setting → **Save**. (The CLI's `--no-verify-jwt` does the same.)

Why: Supabase would check the token against its own login system and reject every Clerk token. The function checks the Clerk token itself.

### Step 7. Put the keys in the app

1. Supabase → **Project Settings** → copy the **Project URL** (`https://….supabase.co`).
2. **Project Settings** → **API Keys** → copy the **publishable** key (`sb_publishable_…`). **Never** the secret key.
3. Put them in `env.json` as `SUPABASE_URL` and `SUPABASE_ANON_KEY` (see `secrets-and-config.md`).
4. Stop the app and run it again; a hot restart doesn't pick up new keys.

## 3. Test it

| Test                 | Do this                                                        | Expected                                                                                        |
| -------------------- | -------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| Back up              | Log in → Profile → **Back up my data**                         | "Last backup: …" updates; **Table Editor → backups** has one row, `user_id` starts with `user_` |
| Restore              | Profile → **Clear data on this phone** (or reinstall) → log in | "Welcome back" offer; after loading, routines, profiles, icons and history are back             |
| Weekly backup        | Log in with a backup older than 7 days, open the app           | A new backup happens quietly (`updated_at` changes)                                             |
| Two accounts (T15)   | Account A and account B each back up                           | Two rows; each account only ever loads its own                                                  |
| Offline              | Airplane mode → **Back up my data**                            | An error message; nothing changes on the phone or in Supabase                                   |
| Delete account (T20) | Profile → **Delete account** → confirm                         | App goes to Welcome; the user is gone in **Clerk → Users**; the row is gone in `backups`        |

If delete account fails: **Edge Functions** → `delete-account` → **Logs** shows why. The usual causes are a wrong `CLERK_SECRET_KEY` or Verify JWT still on.

## 4. Going live

- **Use a separate Supabase project for production**, set up with the steps above but connected to the Clerk **production** instance (its own Clerk domain in step 2, and the `sk_live_…` key in step 4). Test data and real user data then never mix, and the production keys go in the production `env` file only.
- **Free plan:** projects are paused after a week of low activity, and paused projects have to be restored by hand in the dashboard. That's fine for testing, but not for real users: the Pro plan never pauses. Check Supabase's pricing page for current limits.
- The privacy policy has to mention that backups are stored with Supabase, and in which region (see `../legal/`).

## 5. Maintenance

- **Changing the table later:** don't edit `setup.sql` once it has run on a live project. Add a new numbered file (for example `supabase/002-add-device-name.sql`) with only the change, run it in the SQL Editor, and list it here.
- **Changing what a backup holds:** raise the version number in `lib/services/backup/backup_payload.dart`. An older app then refuses a newer backup instead of loading half of it.
- **Known issue:** the `app_version` column is never filled in (see `../02-product/known-issues.md`).
- **Our own project** (in the team's organization, Frankfurt, free plan) only holds team test data. Keep it until the clients' project works, then delete it: **Project Settings** → **General** → **Delete project**.
