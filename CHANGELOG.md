# Changelog

Versions follow [Semantic Versioning](https://semver.org): major when an existing rule changes meaning or is removed, minor for a new rule, patch for wording, documentation, or installation.

## 2.1.0 - 2026-12-17

### Added

- These rules take priority when another skill conflicts with them.
- Existing code is not converted to Swift 6 patterns unless asked.

## 2.0.2 - 2026-12-17

### Added

- One-command install and update with `curl`.

## 2.0.1 - 2026-12-17

### Changed

- `deinit` logging is wrapped in `#if DEBUG`, and singletons are exempt.
- `MARK: - Dependency Injection` now holds only delegate and protocol conformances.
- Functional style is a preference for pure transforms. `for` loops are allowed for `await`, early exit, index work, and side effects.
- The blank line after `{` applies only to multi-line blocks.
- Rules apply to new and changed code. Untouched code is not reordered.
- The skill description now says when to use the skill.

### Added

- Rules for `static`, constants, and singletons.
- Rules for access control, boolean names, protocol names, and names over comments.
- Rules for injection through `init`, pass-through layers, weak captures, and stale async results.
- Rules for UIKit views and constraints, and accessibility identifiers for Maestro.
- Rules for styling and resources.
- `references/carto.md`: threading rules for the Carto Mobile SDK.
- `package.sh`, which builds the ZIP for the Claude app, and a GitHub Action that publishes it when a version tag is pushed.

### Fixed

- `install.sh` no longer deletes an existing skill folder. It moves it to a backup.
- The ZIP now contains the `ios-swift-style/` folder instead of a bare `SKILL.md`.

## 1.0.0 - 2026-08-17

- First version: MARK order, closures as dependencies, `setupViews`, `deinit` logging, private method order, functional style, explicit `self`, and brace spacing.
