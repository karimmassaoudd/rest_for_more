# User stories

Every story from Jira, grouped by epic, so the history survives without Jira access.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Get the data

- [ ] Export all issues of project REST from Jira (search all issues → Export → CSV) and save it as `jira-export.csv` next to this file
- [ ] Build the tables below from that export, not by hand from memory

### 2. Epics

- [ ] One table: Epic | Key | What it covers. Known so far: Focus Profiles (REST-13), Account & Authentication (REST-102), Profile & Preferences (REST-104), Data Backup & Sync (REST-110), App List Management, Active Session & Blocking Enforcement, Permissions & Platform Behavior, Polish & Quality. Check the missing keys and whether there are more

### 3. Stories per epic

- [ ] Per epic one table: Key | Story ("As a …, I want …, so that …") | Status | Sprint | Built by | Test (T-number)
- [ ] Done first, then To Do

### 4. Open and dropped stories

- [ ] Still open: REST-187 (whole app in Dutch), anything else in the backlog. Link them from `../07-future/roadmap.md`
- [ ] Closed without building, with the reason and date ("not needed, decided on …")

### 5. Links

- [ ] Each story links to its test in `../06-testing/test-results.md` and its use case in `../03-architecture/use-cases.md`
