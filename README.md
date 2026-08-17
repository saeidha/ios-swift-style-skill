# iOS Swift Style Guide — Agent Skill

Strict Swift coding conventions for the iOS team, packaged as an Agent Skill
(`skill/SKILL.md`) that works across:

- **Claude Code** — CLI and Desktop app (they share `~/.claude/skills`)
- **Antigravity / Antigravity CLI** (AGY, AGY CLI, AGY IDE — they share `~/.gemini/config/skills`)

## Install (per teammate, one-time)

```bash
git clone <this-repo-url> ios-swift-style-skill
cd ios-swift-style-skill
./install.sh
```

This symlinks `skill/` into every tool's global skills directory. Once
installed, `git pull` in this repo updates the skill everywhere immediately —
no need to re-run `install.sh` after the first time.

## Use

The skill triggers automatically whenever Swift code is generated, refactored,
or reviewed. You can also invoke it explicitly:

```bash
claude "/ios-swift-style"
```

or just ask the agent (Claude Code / Antigravity) to write or review Swift
code — the description in `skill/SKILL.md` is enough for it to pick this up.

## Update the rules

Edit `skill/SKILL.md`, commit, push. Everyone who ran `install.sh` gets the
update on their next `git pull` (symlinked, not copied).
