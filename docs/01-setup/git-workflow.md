# Git workflow

How the team works with branches, commits and pull requests, and what to clean up before the handover.

**Repo:** [github.com/karimmassaoudd/rest_for_more](https://github.com/karimmassaoudd/rest_for_more). It's public and owned by Karim's personal GitHub account (see section 5).

## 1. The branches that matter

| Branch               | What it is                                                                                                  |
| -------------------- | ----------------------------------------------------------------------------------------------------------- |
| `Dev-2`              | **The working branch.** All current code is here; every feature branch starts from it and goes back into it |
| `main`               | GitHub's default branch. Last updated on 24 Nov 2026, so it's **66 commits behind `Dev-2`**                 |
| Short-lived branches | One per story or fix, merged into `Dev-2` with a pull request, then deleted                                 |

Anyone who clones the repo gets `main`, so `Dev-2` goes into `main` at the handover (section 5).

```mermaid
gitGraph
  commit id: "main, 24 Nov"
  branch Dev-2
  checkout Dev-2
  commit id: "Dev-2 work"
  branch Feature-Name-15-Topic
  checkout Feature-Name-15-Topic
  commit id: "Add …"
  commit id: "Fix …"
  checkout Dev-2
  merge Feature-Name-15-Topic id: "PR #12"
  branch Bugfix-Name-16-Topic
  checkout Bugfix-Name-16-Topic
  commit id: "Fix … "
  checkout Dev-2
  merge Bugfix-Name-16-Topic id: "PR #13"
  checkout main
  merge Dev-2 id: "Handover" tag: "v1.0-handover"
```

## 2. Working on a change

1. **Start from an up-to-date `Dev-2`:**

   ```
   git checkout Dev-2
   git pull
   git checkout -b Feature-Name-15-Topic
   ```

2. **Name the branch** `Type-Name-Number-Topic`:
   - **Type:** `Feature`, `Bugfix`, `Cleanup` or `Docs`.
   - **Name:** your first name.
   - **Number:** your own counter, one higher than your last branch. It's not the Jira key.
   - **Topic:** a few words in CamelCase.
   - Examples: `Feature-Sylvio-11-RoutineUnlocks`, `Bugfix-Sylvio-12-NavBar`, `Cleanup-Sylvio-13-DebugScreens`.
   - Branches from before December (`dev`, `karims_branch`, `Feature-Karim-2`, `MergeBranc_S&M`, …) don't follow this rule.
3. **Commit** in small steps. The summary is one short line in English that starts with a verb and says what the change does:
   - `Add Clear data on this phone`
   - `Fix "1 apps blocked" with a plural text`
   - `Move app keys from clerk.json to env.json`

   Put the Jira story key (for example `REST-188`) in the pull request description; that's enough to find the story later.

4. **Never commit `env.json`** or any other file with keys (see `secrets-and-config.md`). Check `git status` before every commit.
5. **Before a pull request,** both must pass:

   ```
   flutter analyze
   flutter test
   ```

6. **Push** and open a pull request on GitHub with **base: `Dev-2`** (not `main`, which GitHub picks by default). In the description: what changed, the story key, and how you tested it (emulator or real phone).
7. **Merge** with **Create a merge commit**: no squash or rebase, so every commit stays in the history. Then click **Delete branch**.
8. **Kotlin changes** (`app_blocker_modified/`, `android/`): mention them in the pull request. Everyone has to stop the app and run it again after pulling them (`local-development.md`).

## 3. How it went so far

- **Until 8 Dec 2026:** branches were merged into `Dev-2` on someone's laptop ("Merge branch 'Feature-Karim-4' into Dev"; the messages from that time call `Dev-2` "Dev").
- **From 10 Dec 2026:** every change went through a pull request. PRs #1–#11 are all merge commits into `Dev-2`.
- **Commit style changed** in the same period. Older commits use `feat: …` or free text; newer ones use the short summary style from section 2.

## 4. Useful commands

| What                                   | Command                                                             |
| -------------------------------------- | ------------------------------------------------------------------- |
| Get the latest list of branches        | `git fetch --prune`                                                 |
| Which branches are already in `Dev-2`  | `git branch -r --merged origin/Dev-2`                               |
| Which branches still have other work   | `git branch -r --no-merged origin/Dev-2`                            |
| What a branch has that `Dev-2` doesn't | `git log --oneline origin/Dev-2..origin/<branch>`                   |
| Changes you put aside                  | `git stash list` (GitHub Desktop: **Branch** → **Stashed changes**) |
| Delete a local branch that's merged    | `git branch -d <branch>`                                            |

## 5. Before the handover

Checked on 16 Dec 2026.

- [ ] **Merge the open branches** into `Dev-2`: `Docs-Sylvio-12-Handover` and `Feature-Melita-programme`.
- [ ] **Merge `Dev-2` into `main`** with a pull request (base `main`, compare `Dev-2`). A test merge on 16 Dec had no conflicts, and the result was exactly `Dev-2`. `main` only has two extra merge commits, no extra code.
- [ ] **Tag the final commit** on `main`:

  ```
  git checkout main
  git pull
  git tag -a v1.0-handover -m "Handover to the clients"
  git push origin v1.0-handover
  ```

- [ ] **Keep the old work with unmerged commits** as tags before deleting it. These branches have commits that are not in `Dev-2`. Ask the owner first; most of it was probably redone later (the routine screens, for example).

  | Branch             | Commits not in `Dev-2`           | Last commit         |
  | ------------------ | -------------------------------- | ------------------- |
  | `Feature-Karim`    | 17                               | 11 Nov 2026, Karim  |
  | `Feature-Karim-2`  | 13                               | 10 Nov 2026, Daniël |
  | `dev`              | 12                               | 10 Nov 2026, Daniël |
  | `Feature-Melita-1` | 1 ("Feature branch init commit") | 7 Nov 2026, Daniël  |

  For each one:

  ```
  git tag archive/Feature-Karim origin/Feature-Karim
  git push origin archive/Feature-Karim
  ```

- [ ] **Delete the branches that are already in `Dev-2`** on GitHub (**Branches** → 🗑). On 16 Dec these were:
      `Bugfix-Sylvio-10-AppCount`, `Bugfix-Sylvio-12-NavBar`, `Cleanup-Sylvio-6`, `Cleanup-Sylvio-7-Env`, `Cleanup-Sylvio-9-VSCodeEnv`, `Cleanup-Sylvio-13-DebugScreens`, `Dev-Backup`, `Feature-Daniël`, `Feature-Daniël-2`, `Feature-Daniël-DynamicData`, `Feature-Karim-3`, `Feature-Karim-4`, `Feature-Karim-Import`, `Feature-Melita-2`, `Feature-Sylvio-1`, `Feature-Sylvio-2`, `Feature-Sylvio-3-Sprint6`, `Feature-Sylvio-4-Progress-SaveFile`, `Feature-Sylvio-5-Backup`, `Feature-Sylvio-8-ClearData`, `Feature-Sylvio-11-RoutineUnlocks`, `Feature-Sylvio-14-EndRoutine`, `MergeBranc_S&M`, `MergeIssue-Fix-1`, `feat-sylvio-combining-work-into-one-for-sprint3-presentation`, `karims_branch`, `melita-feature-3-sprint6`.
      Run the `--merged` command from section 4 again first; the list may have changed.
- [ ] **Check for stashes** on every laptop (`git stash list`). There may be a GitHub Desktop stash from 7 Dec on `Feature-Sylvio-3-Sprint6`.
- [ ] **Decide who owns the repo.** It's in Karim's personal account. Either:
  - Karim transfers it to the clients: **Settings** → **General** → **Danger Zone** → **Transfer ownership**; or
  - the clients fork it, or get admin rights as collaborators (**Settings** → **Collaborators**).
- [ ] **Decide on public or private.** The repo is public now. No keys are in it (`env.json` is ignored); the shared debug key is in it on purpose (`secrets-and-config.md`).
- [ ] **After the merge into `main`,** this page's section 1 changes: `main` becomes the branch to start from, or `Dev-2` stays and is made the default branch (**Settings** → **General** → **Default branch**).
