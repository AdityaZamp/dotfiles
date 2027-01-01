#!/usr/bin/env bash
# Run by `coder dotfiles` on workspace start. Idempotent.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

link() {
  local src="$1" dest="$2"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    echo "skipping $dest, a real file is already there"
    return
  fi
  ln -sfn "$src" "$dest"
}

# Personal Claude Code layer: rules, skills, agents and hooks that sit on top of each repo's own.
for kind in rules skills agents hooks; do
  mkdir -p "$HOME/.claude/$kind"
  for src in "$DOTFILES/claude/$kind"/*; do
    [ -e "$src" ] || continue
    link "$src" "$HOME/.claude/$kind/$(basename "$src")"
  done
done

# Brain: notes shared by every repo. Copied once, never linked, because this repo is public and the notes are not.
if [ ! -e "$HOME/brain" ]; then
  rm -rf "$HOME/.brain.tmp"
  cp -r "$DOTFILES/claude/brain" "$HOME/.brain.tmp"
  mv "$HOME/.brain.tmp" "$HOME/brain" # so a copy cut short is retried, not kept
fi
# A rule that points at the index, so every session loads it without a hook.
link "$HOME/brain/index.md" "$HOME/.claude/rules/brain-index.md"

# Run /reflect when a chat ends. Merged into settings.json, because that file also holds settings from other tools.
SETTINGS="$HOME/.claude/settings.json"
REFLECT_HOOK='$HOME/.claude/hooks/reflect-on-exit.sh'
[ -s "$SETTINGS" ] || echo '{}' >"$SETTINGS"
if ! grep -qF 'hooks/reflect-on-exit.sh' "$SETTINGS"; then
  if jq --arg cmd "$REFLECT_HOOK" '.hooks.SessionEnd += [{hooks: [{type: "command", command: $cmd}]}]' "$SETTINGS" >"$SETTINGS.tmp"; then
    cat "$SETTINGS.tmp" >"$SETTINGS" # keeps the file's permissions
  else
    echo "could not add the reflect hook to settings.json"
  fi
  rm -f "$SETTINGS.tmp"
fi

# Superpowers plugin, so every session starts with its skills. Both commands are no-ops when already done.
if command -v claude >/dev/null; then
  claude plugin marketplace add anthropics/claude-plugins-official </dev/null >/dev/null &&
    claude plugin install superpowers@claude-plugins-official </dev/null >/dev/null ||
    echo "could not install the superpowers plugin"
else
  echo "claude not on PATH, skipping the superpowers plugin"
fi
