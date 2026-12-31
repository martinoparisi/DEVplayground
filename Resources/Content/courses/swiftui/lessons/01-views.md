## Describe, don't command

SwiftUI is Apple's declarative UI framework for iOS, macOS, watchOS, tvOS and visionOS. You don't create a label and later change its text; you write a function from **state** to a **description** of the UI, and SwiftUI updates the screen whenever the state changes.

```swift norun
import SwiftUI

struct ProfileCard: View {
    let name: String
    let lessons: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name).font(.title.bold())
            Text("\(lessons) lessons completed").foregroundStyle(.secondary)
            if lessons >= 10 {
                Label("Streak master", systemImage: "flame.fill").foregroundStyle(.orange)
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

#Preview { ProfileCard(name: "Ada", lessons: 12) }
```

- A view is a lightweight **struct** conforming to `View`; its `body` returns `some View` (one concrete, compiler-known type).
- Views are cheap values recreated often; SwiftUI diffs the descriptions and updates only what changed.
- Modifiers (`.padding()`, `.font()`) return new, wrapped views.

## The magic inside `body`: result builders

How can `VStack { Text(…); Text(…); if … { Label(…) } }` contain a list of different views and an `if`? The closure is transformed by a **result builder** (`@ViewBuilder`). The compiler rewrites each statement into calls like `buildBlock`, `buildOptional` and `buildEither`. You can write your own builder — this one builds a list of strings instead of views:

```swift
@resultBuilder
enum LinesBuilder {
    static func buildBlock(_ parts: [String]...) -> [String] { parts.flatMap { $0 } }
    static func buildExpression(_ line: String) -> [String] { [line] }
    static func buildOptional(_ part: [String]?) -> [String] { part ?? [] }
    static func buildEither(first: [String]) -> [String] { first }
    static func buildEither(second: [String]) -> [String] { second }
    static func buildArray(_ parts: [[String]]) -> [String] { parts.flatMap { $0 } }
}

func page(@LinesBuilder _ content: () -> [String]) -> String {
    content().joined(separator: "\n")
}

let lessons = 12
let badges = ["streak", "night owl"]
print(page {
    "Ada"
    "\(lessons) lessons completed"
    if lessons >= 10 {
        "★ Streak master"
    } else {
        "Keep going!"
    }
    for badge in badges {
        "• \(badge)"
    }
})
```

SwiftUI's `@ViewBuilder` does the same, producing types such as `TupleView<(Text, Text, Optional<Label>)>`.

```quiz id=sui-views-q1 type=single skill=sui-views
? What does a SwiftUI view's `body` return?
+ A description of views (`some View`) that SwiftUI renders and diffs
- A UIKit `UIView` instance that stays on screen
- Nothing: it draws directly with Core Graphics
> Views are values describing the UI; SwiftUI manages the real rendering.
```

```quiz id=sui-views-q2 type=truefalse skill=sui-views
? An `if` statement inside a VStack's closure works because the closure is a result builder.
= true
> @ViewBuilder translates if/else into buildOptional/buildEither calls.
```

```exercise
sui-ex-builder
```

> [!SUMMARY]
> - Views are structs with a `body`; SwiftUI re-evaluates them when state changes.
> - Modifiers wrap views and return new ones.
> - `@ViewBuilder` is a result builder: statements become `buildBlock`/`buildOptional`/`buildEither`/`buildArray` calls.
