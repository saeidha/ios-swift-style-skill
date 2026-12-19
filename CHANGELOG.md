# Changelog

Versions follow [Semantic Versioning](https://semver.org): major when an existing rule changes meaning or is removed, minor for a new rule, patch for wording, documentation, or installation.

## 2.3.0 - 2026-12-19

### Added

- Rule 20: every new view or view controller gets a layout doc comment with its description, components, containers, notes, and an ASCII diagram.

### Changed

- Rule 5 (names over comments) has an exception for the layout doc comment of a view.

## 2.2.0 - 2026-12-18

### Added

- Applying style never changes behavior. A rule that would change behavior is skipped and reported.
- `MARK: - Types` comes first and holds nested enums and structs.
- Structs and enums under about 20 lines do not need MARKs.
- A constant used by several private classes in one file stays `fileprivate`.
- Rule 18: style in Swift Testing suites.
- Rule 19: one empty line between entries in `.strings` files.

### Changed

- The description says to open the skill before the first Edit or Write on a `.swift` file, also in agents and subagents.
- Weak captures: a one-shot Task may capture `self` strongly. A Task that can run forever must be stored and cancelled.
- No empty line after `case X:` in a `switch`, and one empty line between cases.
- `left` and `right` stay where a view forces its direction with `semanticContentAttribute`.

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
