# dev-sync

Keeps a chosen list of projects in step between Macs, driven from Claude Code.

- `/push` commits and pushes the current project
- `/push-all` commits and pushes every project in `projects.txt`
- `/pull-all` pulls every project in `projects.txt`

Commit messages: Claude writes the subject from the real changes; the script adds "Synced from <Mac>, <time>" underneath.

## Setup on each Mac (once)

    chmod +x ~/Developer/dev-sync/sync.sh
    mkdir -p ~/.claude/skills
    for s in push push-all pull-all; do ln -sfn ~/Developer/dev-sync/skills/$s ~/.claude/skills/$s; done

To add or remove a project, edit `projects.txt`.
