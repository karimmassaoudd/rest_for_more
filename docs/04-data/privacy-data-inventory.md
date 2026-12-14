# Privacy data inventory

Every piece of personal data the app handles: what, why, where, how long, and how to delete it. This is the input for `../legal/privacy-policy-draft.md`.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. The inventory

- [ ] One table: Data | Why it's needed | Where | Leaves the phone? | How long | How the user deletes it
- [ ] Account: email, first and last name, Google link (Clerk). Only for users who make an account
- [ ] Backup: routines, focus and routine history, profiles with app names (Supabase, EU region). Only when logged in
- [ ] On the phone only: everything in `data-storage.md`
- [ ] Not stored: onboarding answers (for now), sleep data, location, contacts, message content, any payment data

### 2. Sensitive data

- [ ] Which data could count as health data under GDPR: routine and focus history around bedtime, and which apps someone tries to open. The clients' brief warns about this
- [ ] App names in the history show which apps someone uses. Treat them as personal

### 3. The user's control

- [ ] Guest use needs no account and sends nothing anywhere
- [ ] Backup only after logging in; clear data, delete account and the restore question are all in Profile
- [ ] What the clients still need to decide: legal basis, how long backups are kept, who can see the Supabase and Clerk dashboards

### 4. What the app doesn't collect

- [ ] Matches the "do not collect" column in the clients' brief (05): no date of birth, address, medical records, assumed sleep stages, message content, or payment data. Check each one against the code
