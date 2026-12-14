# Security

How user accounts and data are protected, what Clerk and Supabase handle for us, and what the clients must keep checking. Privacy (what data, why, how long) is in `privacy-data-inventory.md`.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. The main idea

- [ ] We never handle passwords ourselves: Clerk stores and checks them, and the app only gets a short-lived session token
- [ ] Guests send nothing anywhere; the only personal data online is the account (Clerk) and the backup (Supabase)
- [ ] The real risks are in our own setup: a leaked secret key, wrong table rules, or a protection switched off

### 2. What Clerk does for us (check each one in the dashboard, and run `clerk security`)

- [ ] Passwords stored with bcrypt, never readable
- [ ] New passwords checked against known leaked passwords (HaveIBeenPwned)
- [ ] Account lockout after too many wrong passwords (default 100, then 1 hour). Decide whether a lower limit fits
- [ ] Bot sign-up protection (Cloudflare Turnstile). Check it also works with our own sign-up screens in the Flutter app, not only Clerk's web pages
- [ ] Email verification on sign-up
- [ ] Optional: two-step login (MFA). Decide whether it's worth it for this app

### 3. What we do ourselves

- [ ] Supabase row-level security: each user can only reach their own backup row. Tested with two accounts (T15); test again after every change to `setup.sql`
- [ ] Only public keys in the app (`env.json`); the Clerk secret key and the Supabase service-role key exist only on the server
- [ ] The `delete-account` function checks the Clerk token itself before deleting anything
- [ ] Nothing secret in git, screenshots, Teams or the docs (see `../01-setup/secrets-and-config.md`)
- [ ] Logs don't print personal data or tokens. Check the `debugPrint` lines in `auth_flow.dart` and `backup_service.dart`

### 4. What the clients must keep doing

- [ ] Use strong passwords and two-step login on their own Clerk, Supabase, Google and GitHub accounts: whoever gets into those dashboards gets all user data
- [ ] Give dashboard access only to people who need it, and remove students after the handover
- [ ] If a secret key ever leaks: create a new one in the dashboard, replace it in Supabase, and delete the old one
- [ ] Keep `clerk_flutter`, `supabase_flutter` and the Edge Function packages updated for security fixes

### 5. Known limits

- [ ] Blocking itself can be switched off by the user in Android settings; that's a design limit, not a security hole (see `../02-product/limitations.md`)
- [ ] Data on the phone isn't encrypted by the app beyond what Android does; anyone with the unlocked phone can see it. Decide whether that's acceptable
