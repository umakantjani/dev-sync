#!/bin/bash
# dev-sync: keep a chosen list of projects in step between Macs.
#
#   sync.sh status                    one line per listed project: path, branch, dirty, ahead
#   sync.sh push [dir] ["message"]    commit everything and push (no dir = every listed project)
#   sync.sh pull [dir]                fast-forward pull, lists what came in (no dir = every listed project)
#
# Works with the macOS system bash (3.2).

ROOT="${DEV_ROOT:-$HOME/Developer}"
LIST="$ROOT/dev-sync/projects.txt"
MODE="${1:-status}"
HOST="$(scutil --get ComputerName 2>/dev/null || hostname)"
STAMP="$(date '+%Y-%m-%d %H:%M')"
fail=0

is_repo() { git -C "$1" rev-parse --git-dir >/dev/null 2>&1; }

status_one() {
  local dir="$1" name; name="$(basename "$1")"
  if ! is_repo "$dir"; then printf '%s\tNOT A GIT REPO\n' "$dir"; fail=1; return; fi
  local branch dirty ahead
  branch="$(git -C "$dir" branch --show-current)"
  dirty="$(git -C "$dir" status --porcelain | wc -l | tr -d ' ')"
  ahead="$(git -C "$dir" rev-list --count '@{u}..HEAD' 2>/dev/null || echo 'no-upstream')"
  printf '%s\tbranch=%s\tdirty=%s\tahead=%s\n' "$dir" "$branch" "$dirty" "$ahead"
}

push_one() {
  local dir="$1" msg="$2" name; name="$(basename "$1")"
  if ! is_repo "$dir"; then echo "✗ $name: not a git repo"; fail=1; return; fi
  local branch; branch="$(git -C "$dir" branch --show-current)"
  git -C "$dir" add -A
  if ! git -C "$dir" diff --cached --quiet; then
    if [ -n "$msg" ]; then
      git -C "$dir" commit -q -m "$msg" -m "Synced from $HOST, $STAMP" || { echo "✗ $name: commit failed"; fail=1; return; }
    else
      git -C "$dir" commit -q -m "WIP sync from $HOST, $STAMP" || { echo "✗ $name: commit failed"; fail=1; return; }
    fi
    committed=" (new commit: $(git -C "$dir" log -1 --format=%s))"
  else
    committed=" (nothing new to commit)"
  fi
  if git -C "$dir" push -u origin HEAD --quiet 2>/tmp/dev-sync-err.$$; then
    echo "✓ $name [$branch]: pushed$committed"
  else
    echo "✗ $name [$branch]: push failed$committed"; sed 's/^/    /' /tmp/dev-sync-err.$$; fail=1
  fi
  rm -f /tmp/dev-sync-err.$$
}

pull_one() {
  local dir="$1" name; name="$(basename "$1")"
  if ! is_repo "$dir"; then echo "✗ $name: not a git repo"; fail=1; return; fi
  local branch before after; branch="$(git -C "$dir" branch --show-current)"
  if [ -n "$(git -C "$dir" status --porcelain)" ]; then
    echo "⚠ $name [$branch]: uncommitted changes here, skipped"; fail=1; return
  fi
  before="$(git -C "$dir" rev-parse HEAD)"
  if git -C "$dir" pull --ff-only --quiet 2>/tmp/dev-sync-err.$$; then
    after="$(git -C "$dir" rev-parse HEAD)"
    if [ "$before" = "$after" ]; then
      echo "✓ $name [$branch]: already up to date"
    else
      echo "✓ $name [$branch]: pulled $(git -C "$dir" rev-list --count "$before..$after") commit(s)"
      git -C "$dir" log --format='    %s%n      %b' "$before..$after" | sed '/^ *$/d'
      git -C "$dir" diff --stat "$before" "$after" | tail -1 | sed 's/^/   /'
    fi
  else
    echo "✗ $name [$branch]: pull failed"; sed 's/^/    /' /tmp/dev-sync-err.$$; fail=1
  fi
  rm -f /tmp/dev-sync-err.$$
}

push_all_one() { push_one "$1" ""; }

each_project() {
  if [ ! -f "$LIST" ]; then echo "✗ no project list at $LIST"; exit 1; fi
  while IFS= read -r p || [ -n "$p" ]; do
    case "$p" in ''|\#*) continue ;; esac
    "$@" "$ROOT/$p"
  done < "$LIST"
}

case "$MODE" in
  status) each_project status_one ;;
  push)   if [ -n "${2:-}" ]; then push_one "$2" "${3:-}"; else each_project push_all_one; fi ;;
  pull)   if [ -n "${2:-}" ]; then pull_one "$2"; else each_project pull_one; fi ;;
  *)      echo "usage: sync.sh status | push [dir] [\"message\"] | pull [dir]"; exit 2 ;;
esac
exit $fail
