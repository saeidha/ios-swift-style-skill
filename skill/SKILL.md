---
name: ios-swift-style
description: Applies Saeid's Swift and iOS conventions - MARK order, dependency injection, static usage, concurrency, UIKit layout, accessibility identifiers for Maestro, and Carto map threading. Use whenever writing, refactoring, or reviewing Swift code, including small edits to .swift and .strings files. Open this skill before the first Edit or Write on a .swift file, both in the main session and when working as an agent or subagent.
metadata:
  version: "2.3.0"
---

# iOS Swift Style

Follow these rules whenever you generate, refactor, or review Swift code.

- **Behavior first:** applying style never changes behavior. If following a rule would change what the code does, do not apply it, and report it instead.
- **Carto map code** (`NT*` types): also read [references/carto.md](references/carto.md) before you start.
- **Existing files:** apply the rules to the code you add or change. Do not reorder or reformat untouched code unless asked.
- **Reviews:** report violations with file and line. Do not edit unless asked.
- **Other skills:** if another Swift, SwiftUI, or testing skill conflicts with these rules, these rules win. Use that skill for what is not covered here.
- **Swift 6 patterns:** do not convert existing code to patterns such as `Task { @concurrent in }`, or move queue-based code to actors, unless asked.

## Layout

### 1. MARK order

Use these sections in this exact order and leave out the empty ones:

```swift
// MARK: - Types
// MARK: - Dependency
// MARK: - Initializer
// MARK: - Life Cycle
// MARK: - Outlets and UI Stuff
// MARK: - Private Properties
// MARK: - Public Properties
// MARK: - Public Methods
// MARK: - Private Methods
// MARK: - Dependency Injection
```

- Exactly one empty line before a `// MARK:`, none after it.
- **Types** holds nested enums and structs. Nested types always go here.
- Structs and enums shorter than about 20 lines do not need MARKs. Use them in larger types and in every class.
- **Dependency** holds injected properties, delegates, and closure properties such as `var onRetry: (() -> Void)?`.
- **Life Cycle** includes `deinit`.
- **Dependency Injection** comes last and holds only delegate and protocol conformances, each in its own extension. Injected properties never go here.

### 2. Private method order

In `Private Methods`, `setupViews` comes first and `bindingViewModel` second, when they exist. Name layout setup `setupViews`, never `setupLayout`.

### 3. Blank line after an opening brace

Add exactly one empty line after the `{` of every multi-line type, function, closure, and control-flow block. Single-line blocks are exempt:

```swift
guard let url = self.url else { return }
let names = users.map { $0.name }
```

`case X:` in a `switch` is not a brace, so this rule does not apply to it: no empty line after a `case`. Put one empty line between cases:

```swift
switch state {

case .loading:
    self.spinner.startAnimating()

case .loaded(let items):
    self.show(items)
}
```

### 4. Explicit self

Always write `self.` for instance members. In static code, use `Self.` for static members.

### 5. Names over comments

Say it with a descriptive name or a small, well-named helper instead of a comment. Do not add comments that explain what or why. Leave existing comments alone unless asked. The one exception is the layout doc comment of a view (rule 20).

## Types and members

### 6. Access and type choice

- Classes are `final` unless they are subclassed.
- Use `private` by default, and `private(set) var` for state that others only read. Prefer `private` to `fileprivate`.
- A constant used by several private classes in one file stays `fileprivate`. This is the allowed exception to preferring `private`.
- Booleans read as questions: `is`, `has`, `should`, `can`, `did`, `needs`. Replace mutually exclusive booleans with an enum.

### 7. When to use static

Take the first line that fits:

1. It has dependencies or must be mocked: an instance injected through `init`, not static.
2. It reads or changes `self`: an instance method.
3. Several types use it, or it is tested on its own: a `static func` in a caseless `enum`, with all input passed as parameters.
4. Only this type uses it: `private static func`, called with `Self.`.

```swift
enum DistanceFormatter {

    private static let metersPerKilometer: Double = 1000

    static func kilometers(fromMeters meters: Double) -> Double {

        meters / Self.metersPerKilometer
    }
}
```

- **Constants:** fixed values shared by all instances are `private static let`, under `Private Properties`. A constant shared by several private classes in one file follows rule 6.
- **`static let shared`:** only for app-wide services, with a `private init`. Callers still receive it through `init` (rule 9), so they stay testable.
- **Stored `static var`:** avoid it. If it is unavoidable, keep it `private` and isolated, for example in a `@MainActor enum`.

### 8. Deinit logging

Every class has a `deinit` that logs only in debug builds. Singletons are exempt.

```swift
deinit {

    #if DEBUG
    print("🗑 ClassName")
    #endif
}
```

## Architecture

### 9. Inject through init

Dependencies are `private let` and arrive through `init`, with production defaults. Do not reach for a shared instance inside a method.

```swift
init(storage: ProfileStoring = ProfileStorage.shared) {

    self.storage = storage
}
```

### 10. Protocol naming

- Repositories: protocol `X`, implementation `XImpl` (`ProfileRepository`, `ProfileRepositoryImpl`).
- Other collaborators: a capability name ending in `-ing` (`ProfileStoring`).

### 11. No pass-through layers

Do not add a UseCase, ViewModel, or other layer that only forwards calls.

### 12. Functional style

Prefer `map`, `filter`, `compactMap`, and `reduce` for pure data transforms. A `for` loop is fine for `await`, early exit, index work, or side effects.

## Concurrency and memory

### 13. Weak captures

Use `[weak self]` in stored closures and Combine sinks. When a screen stores a closure that refers to the screen itself, capture the screen weakly too:

```swift
errorViewController.onRetry = { [weak self, weak errorViewController] in

    errorViewController?.dismiss(animated: true)
    self?.reload()
}
```

A one-shot Task that finishes on its own may capture `self` strongly. If its result is no longer wanted after the screen goes away, store and cancel it (rule 14). A Task that can run forever, such as `for await` over notifications, must be stored and cancelled when its owner goes away. If it is cancelled in `deinit`, capture `self` weakly and unwrap it inside each iteration, never once before the loop.

### 14. Stale async results

When newer work can replace older work, store the Task, cancel it before starting again, and check after every `await` that the result is still wanted. A cancelled Task must not show an error.

```swift
self.refreshTask?.cancel()
self.refreshTask = Task { [weak self] in

    let forecast = await repository.fetchForecast()
    guard !Task.isCancelled else { return }
    self?.show(forecast)
}
```

If the subject of the screen can change without cancelling the Task, also compare an id or a generation counter.

## UIKit

### 15. Views and constraints

- Build subviews as `private let` with a closure. Use `lazy var` only when the closure needs `self`.
- In `setupViews`, add the subviews, then activate the constraints in one `NSLayoutConstraint.activate([...])`, then apply the style.
- Use leading and trailing anchors, never left and right, so RTL works.
- **Exception:** when a view's direction is forced with `semanticContentAttribute` (for example `.forceRightToLeft` on an info box), `left` and `right` there are deliberate. Keep them and do not convert them to leading and trailing. Before converting existing `left`/`right` code, check whether the view or one of its ancestors forces its direction. Projects that never force a direction are not affected.

### 16. Accessibility identifiers for Maestro

Every new view that a user interacts with, or that a test must see, gets a fixed `accessibilityIdentifier`. Maestro finds it by `id`.

```swift
private func assignAccessibilityIdentifiers() {

    self.saveButton.accessibilityIdentifier = "profile.editSheet.saveButton"
    self.closeButton.accessibilityIdentifier = "profile.editSheet.closeButton"
    self.closeButton.accessibilityLabel = "CLOSE".localized()
}
```

- Name it `feature.screen.element`. Never localize it or build it from visible text.
- Set all of a screen's identifiers in one `assignAccessibilityIdentifiers()`, called from `setupViews`.
- Do not use `accessibilityLabel` as a test hook: VoiceOver reads it aloud and it changes with the language. Icon-only buttons do need a localized label, for VoiceOver.
- Do not set `isAccessibilityElement = true` on a container whose children must be found. It hides them from VoiceOver and Maestro.

### 17. Styling and resources

- Use the project's own font, color, and localization helpers when they exist, not raw `UIFont(...)`, fixed colors, or `NSLocalizedString`.
- Load images with `UIImage(resource:)`, not `UIImage(named:)`.
- Set theme colors in one `changedStyle()` method, so theme changes apply.
- Take text alignment and `semanticContentAttribute` from the app's language setting, except where a view deliberately forces its direction (rule 15).

## Tests

### 18. Swift Testing

- Explicit `self.`/`Self.` (rule 4) and the empty line after `{` (rule 3) apply in tests too.
- Test suites do not need `deinit` (rule 8) or the full MARK order (rule 1).
- Style edits never change test names, tags, traits, or assertions.

## Localization

### 19. Strings files

- In `.strings` files, put exactly one empty line between entries.
- Never change keys or values while fixing spacing.

## Documentation

### 20. Layout doc comment for views

Every new `UIView`, `UIViewController`, or cell subclass gets a `/** ... */` block directly above its declaration. It describes what the view shows and how it is laid out. When you change the layout of an existing view, update its comment. Do not add one to untouched views.

```swift
/**
 * ## description
 * Length badge under the comment field. It shows a small pill with either the brief or the detailed label,
 * or nothing when the comment is too short for a mark.
 *
 * ## Layout Components
 *
 * 1.  **pillView**: A `UIView` with a 28 pt height and a corner radius of 14. Its color depends on the mark.
 * 2.  **textLabel**: Bold 12 pt, right-aligned, `.forceRightToLeft`. It shows the localized label.
 *
 * ## Structural Containers
 *
 * - **self (InfoBoxCommentLengthMarkView)**: The container. Its only subview is [1].
 * - **pillView**: Holds [2] inside, with 12 pt insets on both sides.
 *
 * ## Layout Notes
 * The pill is pinned to the top, bottom and right of the view. Its leading edge is greater-than-or-equal to
 * the view's leading edge, so the pill is only as wide as its text.
 *
 *   +---------------------------------------------------+
 *   | self (InfoBoxCommentLengthMarkView)               |
 *   |                 +-----------------------------+   |
 *   |                 | 12 pt  [2] textLabel  12 pt |   |
 *   |                 +-----------------------------+   |
 *   |                 [1] pillView, 28 pt tall          |
 *   +---------------------------------------------------+
 */
final class InfoBoxCommentLengthMarkView: UIView {
```

- Write it in English, with the sections in this order: `## description`, `## Layout Components`, `## Structural Containers`, `## Layout Notes`, then the diagram.
- **Layout Components** lists every subview that `setupViews` adds, numbered, with the property name in bold, its type, and its sizes in pt, fonts, alignment, and colors that matter.
- **Structural Containers** says which view holds which, by number. **Layout Notes** covers pinning, priorities, hand-set frames, and public constants. Leave out a section that has nothing to say.
- The diagram comes last. Its numbers match the list. Show insets, sizes, and the direction of the arrow or edge that matters.
- Helper types in the same file get their own `### TypeName` paragraph under the description.
- Keep the numbers, names, and sizes in step with the code. A comment that no longer matches the layout is worse than none.
