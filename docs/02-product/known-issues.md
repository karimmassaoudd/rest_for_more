# Known issues

Open bugs at handover, so the next team doesn't have to find them again.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Format

- [ ] One entry per bug: ID, title, steps to reproduce, expected vs. actual, severity (blocks use / annoying / cosmetic), workaround, related story or branch
- [ ] Newest or most severe first

### 2. Where to collect them

- [ ] Open bugs in Jira
- [ ] Findings from the usability tests that weren't fixed
- [ ] Things the team noticed while testing (ask everyone once)

### 3. Rule from the clients' brief

- [ ] No open bug may make emergency unlock fail, claim blocking is on when it isn't, show another person's data, or lose progress. Those get fixed, not listed. Say here that this was checked

### 4. Check whether these are still true

- [ ] Test values left in the break rules (`models/focus/pause_rules.dart`: short breaks for testing). Check
- [ ] The block screen's "Return to Home" button opens Rest For More, not the home screen; the label may still be wrong. Check
