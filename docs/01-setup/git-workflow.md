# Git workflow

How the team works with branches, commits and pull requests.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

- [ ] Mermaid `gitGraph` showing the workflow: `main`, `Dev-2`, one feature branch that branches off Dev-2 and merges back with a merge commit, and Dev-2 merged into `main` at the handover
- [ ] Main branches: GitHub's default branch is `main`, but all current work is in `Dev-2`. Before the handover, merge `Dev-2` into `main` (or make `Dev-2` the default), because anyone who clones the repo gets `main`
- [ ] Branch from an up-to-date `Dev-2`; naming `Type-Name-Number-Topic` (e.g. `Feature-Sylvio-11-RoutineUnlocks`, `Bugfix-…`, `Cleanup-…`, `Docs-…`). Older branches from before this rule (`dev`, `karims_branch`, `Feature-Karim-2`, …) don't follow it
- [ ] Story key in the commit summary, e.g. `Add Clear data on this phone (REST-188)`
- [ ] `flutter analyze` and `flutter test` before a PR
- [ ] Merge with "Create a merge commit" (no squash or rebase), then delete the branch
- [ ] Before the handover: delete merged branches on GitHub, check open stashes, tag the final commit
