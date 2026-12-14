# Secrets and config

Every key the project uses, where it comes from and where it goes.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

- [ ] Table of every key: name, where it comes from, public or secret, where it goes
  - In the app (`env.json`, all meant to be public inside the app): `CLERK_PUBLISHABLE_KEY` (`pk_test_…` / `pk_live_…`), `GOOGLE_SERVER_CLIENT_ID` (`….apps.googleusercontent.com`), `SUPABASE_URL`, `SUPABASE_ANON_KEY` (the publishable key, `sb_publishable_…`)
  - On the server only: the Clerk secret key (Supabase Edge Function secret `CLERK_SECRET_KEY`) and the Supabase service-role key (given to the function by Supabase)
- [ ] Explain each key of `env.example.json` here (JSON can't hold comments)
- [ ] Why `env.json` stays out of git even though its values aren't secret: every developer and every build (development / production) can have different values
- [ ] What happens when a key is missing: no Clerk key → the account screens can't start; no Supabase keys → backup is off
- [ ] `android/app/debug.keystore` is in git on purpose: it only signs debug builds (standard password "android"), so Google sign-in works on every laptop. A release keystore and `key.properties` must never be committed
- [ ] `clerk.json` is no longer tracked (REST-186), but it's still in the git history: confirm it only ever held the publishable values
- [ ] Rule: no secrets in the repo, Teams, screenshots or docs
