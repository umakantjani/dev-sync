---
name: push
description: Commit and push only the current project to GitHub, with a commit message written from the actual changes
disable-model-invocation: true
allowed-tools: Bash
---
Push only the project this session is in.

1. Find the project root: `git rev-parse --show-toplevel`.
2. Look at what changed: `git status --short` and `git diff HEAD --stat` (read parts of `git diff HEAD` if the stat alone doesn't tell you what the change is).
3. If there are changes, write ONE commit subject line, 72 characters or fewer, that says what actually changed in plain words (for example "Add Shelf pinned tab and fix sheet height"). No "WIP", no file lists, no quotes or backticks in it.
4. Run: `~/Developer/dev-sync/sync.sh push "<project root>" "<your subject line>"`
   If there were no changes, run it without the message; it will push any commits not yet on GitHub.
   The script adds the "Synced from <Mac>, <time>" line itself. Do not add it.
5. Report the script's result line. If it failed, show the error and stop. Do not try to fix it, force-push, or change branches.
