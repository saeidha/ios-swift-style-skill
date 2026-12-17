#!/usr/bin/env bash
# Installs or updates the ios-swift-style skill for Claude Code and Antigravity (app, IDE, and agy CLI).
#
#   Anywhere:    curl -fsSL https://raw.githubusercontent.com/saeidha/ios-swift-style-skill/main/install.sh | bash
#   In a clone:  ./install.sh
#
# Run through curl, it downloads the skill to ~/.local/share/ios-swift-style-skill, or updates it there.
# Run in a clone, it links that clone. An existing real skill folder is moved to a backup, never deleted.

set -euo pipefail

SKILL_NAME="ios-swift-style"
REPO_URL="${IOS_SWIFT_STYLE_REPO:-https://github.com/saeidha/ios-swift-style-skill.git}"
DOWNLOAD_DIR="$HOME/.local/share/ios-swift-style-skill"

download_or_update() {
  if ! command -v git >/dev/null 2>&1; then
    echo "Error: git is required." >&2
    exit 1
  fi
  if [ ! -d "$DOWNLOAD_DIR/.git" ]; then
    mkdir -p "$(dirname "$DOWNLOAD_DIR")"
    git clone --quiet "$REPO_URL" "$DOWNLOAD_DIR"
    return
  fi
  if [ -n "$(git -C "$DOWNLOAD_DIR" status --porcelain)" ]; then
    echo "Error: $DOWNLOAD_DIR has local changes. Remove or save them, then run this again." >&2
    exit 1
  fi
  git -C "$DOWNLOAD_DIR" fetch --quiet origin main
  git -C "$DOWNLOAD_DIR" checkout --quiet --detach FETCH_HEAD
}

link_skill() {
  local skill_dir="$1" target="$2" tool_dir backup
  mkdir -p "$(dirname "$target")"
  if [ -L "$target" ]; then
    rm "$target"
  elif [ -e "$target" ]; then
    tool_dir="$(basename "$(dirname "$(dirname "$target")")")"
    backup="$HOME/.ios-swift-style-backups/$(date +%Y%m%d-%H%M%S)-$$/${tool_dir#.}"
    mkdir -p "$backup"
    mv "$target" "$backup/"
    echo "Moved existing $target to $backup/$SKILL_NAME"
  fi
  ln -s "$skill_dir" "$target"
  echo "Linked $target -> $skill_dir"
}

main() {
  local script_path="${BASH_SOURCE[0]:-}" repo_dir="" version
  if [ -n "$script_path" ] && [ -f "$script_path" ]; then
    repo_dir="$(cd "$(dirname "$script_path")" && pwd)"
  fi
  if [ -z "$repo_dir" ] || [ ! -f "$repo_dir/skill/SKILL.md" ]; then
    download_or_update
    repo_dir="$DOWNLOAD_DIR"
  fi
  if [ ! -f "$repo_dir/skill/SKILL.md" ]; then
    echo "Error: $repo_dir/skill/SKILL.md not found. Nothing was linked." >&2
    exit 1
  fi

  link_skill "$repo_dir/skill" "$HOME/.claude/skills/$SKILL_NAME"
  link_skill "$repo_dir/skill" "$HOME/.gemini/config/skills/$SKILL_NAME"

  version="$(sed -n 's/^  version: "\(.*\)"$/\1/p' "$repo_dir/skill/SKILL.md")"
  echo "Installed $SKILL_NAME $version. Start a new session in Claude Code or Antigravity to use it."
}

main "$@"
