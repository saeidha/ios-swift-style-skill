#!/usr/bin/env bash
# Links the ios-swift-style skill into Claude Code and Antigravity (app, IDE, and agy CLI).
# Links are used instead of copies, so `git pull` updates every tool.
# An existing real folder is moved to a backup, never deleted.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$REPO_DIR/skill"
SKILL_NAME="ios-swift-style"
BACKUP_DIR="$HOME/.ios-swift-style-backups/$(date +%Y%m%d-%H%M%S)-$$"

TARGETS=(
  "$HOME/.claude/skills/$SKILL_NAME"
  "$HOME/.gemini/config/skills/$SKILL_NAME"
)

if [ ! -f "$SKILL_DIR/SKILL.md" ]; then
  echo "Error: $SKILL_DIR/SKILL.md not found." >&2
  exit 1
fi

for target in "${TARGETS[@]}"; do
  mkdir -p "$(dirname "$target")"
  if [ -L "$target" ]; then
    rm "$target"
  elif [ -e "$target" ]; then
    tool_dir="$(basename "$(dirname "$(dirname "$target")")")"
    backup="$BACKUP_DIR/${tool_dir#.}"
    mkdir -p "$backup"
    mv "$target" "$backup/"
    echo "Moved existing $target to $backup/$SKILL_NAME"
  fi
  ln -s "$SKILL_DIR" "$target"
  echo "Linked $target -> $SKILL_DIR"
done

echo "Done. Restart Claude Code or Antigravity if it is already running."
