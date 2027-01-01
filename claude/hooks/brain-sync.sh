#!/usr/bin/env bash
# Keeps ~/brain the same in every workspace, through my private repo.
# Runs when a chat starts, and when one ends. Problems: ~/.claude/reflect/errors.log
# The git folder sits outside ~/brain, so a run that may edit notes can't change git settings.
set -euo pipefail

STATE="${REFLECT_STATE:-$HOME/.claude/reflect}"
REMOTE="${BRAIN_REMOTE:-ssh://git@github.com/AdityaZamp/brain.git}"
HERE="$(dirname "$(readlink -f "$0")")"

[ -z "${REFLECT_CHILD:-}" ] && [ -f "$HOME/brain/index.md" ] || exit 0
mkdir -p "$STATE"
exec >>"$STATE/errors.log" 2>&1 # a start hook's output would land in the chat
log() { echo "$(date '+%Y-%m-%d %H:%M') brain sync: $1"; }
exec 9>"$STATE/sync.lock"
flock -w 15 9 || { log "another sync is still running"; exit 0; }

# My global git config turns SSH addresses into HTTPS ones, and the key that opens the repo is Coder's SSH key.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0
export GIT_SSH_COMMAND="${GIT_SSH_COMMAND:-coder gitssh --} -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=$HERE/github_known_hosts"
export GIT_DIR="$STATE/brain.git" GIT_WORK_TREE="$HOME/brain"
export GIT_AUTHOR_NAME=brain GIT_AUTHOR_EMAIL=brain@localhost GIT_COMMITTER_NAME=brain GIT_COMMITTER_EMAIL=brain@localhost
cd "$HOME/brain"

# Safe to repeat, so a setup or sync that was cut short repairs itself.
git init -q -b main 2>/dev/null
find "$GIT_DIR" -name '*.lock' -delete # I hold the only lock, so these are left over from a killed run
git config remote.origin.url "$REMOTE"
git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
echo '* merge=union' >"$GIT_DIR/info/attributes" # when two workspaces change the same place, keep both versions

# Every workspace starts from the same commit, the starter notes, so git can tell a deleted note from a new one.
# ponytail: changing claude/brain changes that commit, and new workspaces then bring deleted starter notes back.
if ! git rev-parse -q --verify HEAD >/dev/null; then
  GIT_WORK_TREE="$HERE/../brain" git add -A
  GIT_AUTHOR_DATE="2027-01-01T00:00:00Z" GIT_COMMITTER_DATE="2027-01-01T00:00:00Z" git commit -qm "starter notes"
fi

git add -A
git diff --cached --quiet || git commit -qm "notes from $(hostname)"
for _ in 1 2 3; do
  timeout 10 git fetch -q origin || { log "could not reach the private repo"; exit 1; }
  if git rev-parse -q --verify origin/main >/dev/null; then
    if ! git merge -q --no-edit --allow-unrelated-histories origin/main; then
      git add -A && git commit -q --no-edit || { log "could not merge"; exit 1; }
      log "kept a note that one workspace deleted and another changed. Check that index.md still links to it"
    fi
    [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ] || exit 0
  fi
  if timeout 10 git push -q origin main 2>/dev/null; then exit 0; fi # refused when another workspace pushed first
done
log "could not push"
exit 1
