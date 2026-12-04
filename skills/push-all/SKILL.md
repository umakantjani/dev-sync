---
name: push-all
description: Commit and push every project listed in dev-sync/projects.txt, each with a commit message written from its actual changes
disable-model-invocation: true
allowed-tools: Bash
---
Push every project on the list in ~/Developer/dev-sync/projects.txt. Only those projects; never anything else under ~/Developer.

1. Run `~/Developer/dev-sync/sync.sh status`. Each line is: path, branch, dirty count, commits ahead of GitHub.
2. For each project with dirty greater than 0: run `git -C "<path>" status --short` and `git -C "<path>" diff HEAD --stat` (read parts of the diff if needed), then write ONE commit subject line for that project, 72 characters or fewer, saying what actually changed in plain words. No "WIP", no file lists, no quotes or backticks in it.
3. For each project that is dirty or ahead (or shows no-upstream), run:
   `~/Developer/dev-sync/sync.sh push "<path>" "<subject line>"`
   Leave the message off for projects that are only ahead. The script adds the "Synced from <Mac>, <time>" line itself.
   Skip projects with dirty=0 and ahead=0.
4. Finish with a short list: one line per project with its branch and what happened (pushed with its commit subject, already in sync, or failed with the error).
5. If anything fails, report it and carry on with the other projects. Do not try to fix it, force-push, or change branches.
