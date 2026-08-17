#!/usr/bin/env bash
# Installs the ios-swift-style skill globally for:
#   - Claude Code (CLI + Desktop app share ~/.claude/skills)
#   - Antigravity / Antigravity CLI (AGY, AGY CLI, AGY IDE share ~/.gemini/config/skills)
#
# Symlinks are used (not copies) so `git pull` in this repo updates the
# skill everywhere instantly, for every team member who ran this script.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$REPO_DIR/skill"
SKILL_NAME="ios-swift-style"

TARGETS=(
  "$HOME/.claude/skills/$SKILL_NAME"
  "$HOME/.gemini/config/skills/$SKILL_NAME"
)

for target in "${TARGETS[@]}"; do
  mkdir -p "$(dirname "$target")"
  if [ -L "$target" ] || [ -e "$target" ]; then
    rm -rf "$target"
  fi
  ln -s "$SKILL_DIR" "$target"
  echo "Linked $target -> $SKILL_DIR"
done

echo "Done. Restart Claude Code / Antigravity CLI if already running."
