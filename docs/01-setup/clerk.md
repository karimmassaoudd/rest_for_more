# Clerk (login)

How login works with Clerk, how the client creates their own Clerk app, and how they take it to production.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. How Clerk is used in the app

- [ ] Short explanation: Clerk handles sign-up, login, email codes, password reset and Google sign-in. The app only holds the publishable key. Guests never use Clerk, and the app works without it (Clerk starts in the background, so a slow connection never blocks Home)
- [ ] Where it is in the code: `lib/services/auth/auth_service.dart` (starts Clerk), `auth_flow.dart` (sign-up, log-in, codes, Google, log-out), `auth_errors.dart`, `screens/auth/`, `widgets/auth/clerk_gate.dart` (the "Try again" screen), and the delete-account call to the Supabase function
- [ ] Our current setup, for reference: a development instance on a `clerk.accounts.dev` domain, owned by the team

### 2. Settings we use (check each one in our Clerk dashboard)

- [ ] Sign-in options: email + password, email verification code
- [ ] Password reset by email code
- [ ] First and last name on sign-up (the app sends both). Check whether they're required or optional
- [ ] Google under SSO connections, with custom credentials (the app signs in with a Google token, which needs our own Web client)
- [ ] Supabase integration activated
- [ ] Anything else we changed from Clerk's defaults (session settings, email templates)

### 3. Create a new Clerk app (development)

- [ ] Make a Clerk account and create an application ("Rest For More")
- [ ] Turn on the settings from section 2
- [ ] Google: paste the Web client ID and secret from their own Google project (see `google-sign-in.md`, which comes first)
- [ ] Supabase integration: activate it, copy the Clerk domain, add it in Supabase under third-party auth (see `supabase.md`)
- [ ] Keys: the publishable key goes in `env.json` as `CLERK_PUBLISHABLE_KEY`; the secret key goes **only** into Supabase as `CLERK_SECRET_KEY`
- [ ] Full rebuild (stop and run again), then test: sign up, email code, log in, Google, password reset, log out, delete account
- [ ] Screenshot of each dashboard step, with no keys visible

### 4. Going live (production instance)

- [ ] Why: the development instance is for testing; real users need a production instance on the client's own domain
- [ ] Create the production instance and choose to copy the development settings
- [ ] Link the client's domain, add the DNS records Clerk shows, then deploy certificates
- [ ] Google: production needs their own credentials, and the Google project must be set to "In production"
- [ ] Supabase: turn on the integration in the production instance, and add the production Clerk domain under third-party auth
- [ ] New keys: the production publishable key goes in `env.json` for release builds; the production secret key replaces `CLERK_SECRET_KEY` in Supabase
- [ ] Production starts with no users: test accounts don't carry over
- [ ] Build a release version with the production keys and test it on a real phone
- [ ] Paid Clerk features need a Pro plan in production. Check whether we use any

### 5. Maintenance

- [ ] `clerk_flutter` and `clerk_auth` are beta packages pinned to `0.0.18-beta`; keep both on the same version, and how to update them safely (read the changelog, test every login flow)
- [ ] What happens to our own Clerk app after the handover (delete it, or keep it until the client's app works)
