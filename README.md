# iOS Swift Style: Agent Skill

Saeid's Swift and iOS conventions as an Agent Skill for Claude Code, the Claude app, and Antigravity (app, IDE, and the `agy` CLI).

Current version: **2.0.1** ([changelog](CHANGELOG.md))

## Install

### Claude Code and Antigravity

```bash
git clone git@github.com:saeidha/ios-swift-style-skill.git
cd ios-swift-style-skill
./install.sh
```

The script links `skill/` to:

| Tool | Location |
|---|---|
| Claude Code | `~/.claude/skills/ios-swift-style` |
| Antigravity app, IDE, and `agy` | `~/.gemini/config/skills/ios-swift-style` |

Keep the cloned folder, because the links point to it. If a real folder already exists at one of these locations, it is moved to `~/.ios-swift-style-backups/`.

### Claude app

The app's chat does not read `~/.claude/skills`, so upload a ZIP:

1. Download `ios-swift-style.zip` from the [latest release](https://github.com/saeidha/ios-swift-style-skill/releases/latest).
2. In Claude, open the Skills settings (**Customize > Skills**; the location can differ between versions).
3. Choose to upload a skill and select the ZIP.

## Use

The skill loads by itself when you write, refactor, or review Swift code. To call it directly in Claude Code, type:

```text
/ios-swift-style
```

In Antigravity or the Claude app, ask for it by name, for example: "Review this file with ios-swift-style."

## Update

- **Claude Code and Antigravity:** run `git pull`, then start a new session.
- **Claude app:** download the ZIP from the latest release and upload it again.

## Change the rules

1. Edit `skill/SKILL.md`, or `skill/references/carto.md` for Carto map rules.
2. Update `version` in `skill/SKILL.md` and the version in this README.
3. Add an entry to `CHANGELOG.md`.
4. Commit and push, then push a tag with the same version:

   ```bash
   git tag v2.0.1
   git push origin v2.0.1
   ```

GitHub Actions then builds the ZIP and attaches it to a new release. It stops if the tag does not match the version in all three files. To build a ZIP locally, run `./package.sh`.

## Files

| Path | Purpose |
|---|---|
| `skill/SKILL.md` | General rules |
| `skill/references/carto.md` | Carto map threading, read only for map code |
| `install.sh` | Links the skill into Claude Code and Antigravity |
| `package.sh` | Builds the ZIP for the Claude app |
| `.github/workflows/release.yml` | Publishes the ZIP when a version tag is pushed |
