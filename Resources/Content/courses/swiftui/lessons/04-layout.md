## Stacks, spacers and frames

SwiftUI layout is a negotiation: a parent proposes a size, the child chooses its own, and the parent positions it. The basic tools:

- `HStack`, `VStack`, `ZStack` (overlap), `Grid`, and lazy variants for long scrolling content;
- `Spacer()` takes the free space in a stack;
- `.frame(width:height:alignment:)` and `.frame(maxWidth: .infinity)` propose sizes;
- `.padding()`, `.offset()`, `.overlay()`, `.background()`.

```swift norun
HStack {
    Image(systemName: "book.fill").font(.largeTitle)
    VStack(alignment: .leading) {
        Text("Dune").font(.headline)
        Text("Frank Herbert").font(.subheadline).foregroundStyle(.secondary)
    }
    Spacer()
    Text("4.6 ★")
}
.padding()
.frame(maxWidth: .infinity)
.background(.blue.opacity(0.1), in: .rect(cornerRadius: 12))
```

## Modifier order matters

Each modifier **wraps** the view it's applied to, so `.padding().background(.yellow)` paints the padded area, while `.background(.yellow).padding()` paints only behind the text and adds clear space outside. Thinking of modifiers as nested wrappers explains most layout surprises:

```swift
protocol View { func render() -> String }

struct Text: View {
    let content: String
    init(_ content: String) { self.content = content }
    func render() -> String { content }
}

struct Padding: View { let child: View; func render() -> String { "[ \(child.render()) ]" } }
struct Background: View { let child: View; let color: String; func render() -> String { "\(color)(\(child.render()))" } }

extension View {
    func padding() -> View { Padding(child: self) }
    func background(_ color: String) -> View { Background(child: self, color: color) }
}

print(Text("Hi").padding().background("yellow").render())   // the yellow includes the padding
print(Text("Hi").background("yellow").padding().render())   // the padding sits outside the yellow
```

## From playground to app

SwiftUI apps are built in **Xcode**: File › New › Project › App creates an `@main struct MyApp: App` with a `WindowGroup`. The canvas shows live `#Preview`s while you type; ⌘R runs the app in a simulator or on your Mac. For iPhone apps on a device you need an Apple ID (free provisioning) or a paid developer account for distribution.

```swift norun
import SwiftUI

@main
struct ReadingListApp: App {
    @State private var library = Library()
    var body: some Scene {
        WindowGroup {
            LibraryView().environment(library)
        }
    }
}
```

> [!NOTE] Why the SwiftUI snippets aren't runnable here
> SwiftUI renders through the app's window system, and Swift macros such as `@Observable` and `#Preview` run a compiler plugin that refuses to start inside Dev Playground's sandbox. The exercises therefore practise the underlying Swift — which is the part that transfers directly to your Xcode projects.

```quiz id=sui-layout-q1 type=single skill=sui-layout
? Which code gives a text a red background that includes 16 points of padding around it?
+ `Text("Hi").padding(16).background(.red)`
- `Text("Hi").background(.red).padding(16)`
- `Text("Hi").padding(16).foregroundStyle(.red)`
> The background wraps the already padded view.
```

```quiz id=sui-layout-q2 type=single skill=sui-layout
? In an HStack with a Text, a Spacer and a Text, where does the free space go?
+ To the Spacer, pushing the texts to the edges
- Evenly around every view
- To the first Text
> Spacer is flexible and absorbs the remaining space.
```

```exercise
sui-ex-modifiers
```

> [!SUMMARY]
> - Stacks, Spacer, frame and padding cover most layouts; parents propose, children choose.
> - Modifiers wrap views, so their order changes the result.
> - Apps start from `@main struct …: App` in Xcode, with live previews and simulators.
