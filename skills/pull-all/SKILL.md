---
name: pull-all
description: Pull every project listed in dev-sync/projects.txt from GitHub and summarise what came in
disable-model-invocation: true
allowed-tools: Bash
---
Pull every project on the list in ~/Developer/dev-sync/projects.txt.

1. Run `~/Developer/dev-sync/sync.sh pull`.
2. Finish with a short list: one line per project with its branch and, where commits came in, a one-sentence plain-words summary of what changed (from the commit subjects the script printed, including which Mac they were synced from).
3. Call out every ⚠ or ✗ line clearly. A skipped project means it has uncommitted changes on this Mac. Do not stash, reset, merge, or switch branches to get around it; just report it.
