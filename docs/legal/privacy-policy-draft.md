# Privacy policy (draft)

A starting point for the clients, based on what the app really does at handover. **Not legal advice and not final**: the clients are responsible for the final text and should have it checked. Built from `../04-data/privacy-data-inventory.md`.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Who and what

- [ ] Who is responsible for the data (the clients' company, contact details), to be filled in by the clients
- [ ] What the app is, in one paragraph

### 2. What data, why, and where

- [ ] Using the app as a guest: everything stays on the phone (routines, focus history, profiles, blocked apps, settings). Nothing is sent anywhere
- [ ] With an account: email, first and last name, and the Google link if you use "Continue with Google", stored by Clerk. Check in which country Clerk stores data, and what that means for transfers outside the EU
- [ ] With a backup: your routines, history, focus profiles and app lists, stored by Supabase in the EU, only after you log in
- [ ] What the app never collects: location, contacts, messages, sleep data, payment data, and (for now) onboarding answers

### 3. The accessibility service

- [ ] Explain in plain words what it's used for: to see which app is opened during a focus session or routine, so a blocked app can be covered by the block screen
- [ ] What it doesn't do: it doesn't read screen content or messages, and the app names it sees stay on the phone (they only leave the phone inside your own backup). Check this against the plugin code
- [ ] Google Play also requires a clear in-app explanation before asking for this permission. Link to that screen

### 4. Sensitive data

- [ ] Routine and focus history around bedtime, and which apps someone tries to open, may count as health-related or sensitive data under GDPR. The clients decide the legal basis (e.g. consent) and write it here

### 5. Your rights and control

- [ ] Delete your data: "Clear data on this phone" (Profile), "Delete account" (removes the account and the backup), uninstalling the app
- [ ] Access, correction and other GDPR rights, and how to ask (contact)
- [ ] How long data is kept: backups until you delete your account, or another period the clients choose
- [ ] Children: from which age the app may be used, and parental consent below that (the clients decide; the store age rating follows from it)

### 6. Other parties

- [ ] Clerk (login), Supabase (backup), Google (sign-in): what each receives, with links to their privacy policies
- [ ] No advertising, no tracking, no selling of data. Check this stays true

### 7. Publishing

- [ ] Hosted as a page on the clients' own domain; the same link goes on the Google consent screen, the Play Store listing and inside the app
- [ ] Version and date at the top, and how users are told about changes
