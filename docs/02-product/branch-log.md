# Branch log

Every merged branch and pull request, with the stories it delivered.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Generate it

- [ ] GitHub → Pull requests → Closed, filtered on merged, or `git log Dev-2 --merges --first-parent --date=short --pretty="%ad | %s"`
- [ ] Don't type it from memory

### 2. Format

- [ ] One table, newest first: Date | Branch | PR (link) | Stories (REST-xxx) | What changed (one line) | Author

### 3. The main branches

- [ ] What each one is for: `main` (GitHub's default), `dev` (early shared branch), `Dev-2` (current shared branch, all current work), `Dev-Backup`. Check what `Dev-Backup` was for
- [ ] Which branch the client builds from (see `../01-setup/git-workflow.md`)

### 4. Two periods

- [ ] Early branches, before the naming rule: `Feature-Karim-*`, `karims_branch`, `Feature-Daniël-*`, `Feature-Melita-1/2`, `melita-feature-3-sprint6`, `Feature-Sylvio-1/2`, `MergeBranc_S&M`, `MergeIssue-Fix-1`, `feat-sylvio-combining-work-into-one-for-sprint3-presentation`. One line each on what it was
- [ ] Later branches with the naming rule (`Feature-`, `Bugfix-`, `Cleanup-`, `Docs-` + name + number + topic): one row each in the table

### 5. Open or unmerged

- [ ] Branches not merged into Dev-2, with the reason (e.g. `Feature-Melita-programme`, `Docs-Sylvio-12-Handover` while it's open)

### 6. Before the handover

- [ ] Delete merged branches on GitHub, or say why they stay
- [ ] Note the final commit and tag
