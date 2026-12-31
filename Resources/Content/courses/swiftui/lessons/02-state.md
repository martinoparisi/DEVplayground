## Source of truth

Every piece of data in a SwiftUI app should have **one** owner — its source of truth. Views read it, and SwiftUI re-renders those views when it changes.

| Tool | Use for |
|------|---------|
| `@State private var x` | simple value owned by this view (toggle, text field contents) |
| `@Binding var x` | read/write access to state owned by a parent (passed as `$x`) |
| `@Observable class Model` | shared app/model data; views reading its properties update automatically |
| `@Environment(Model.self)` | inject shared models down the hierarchy |

```swift norun
import SwiftUI

@Observable
final class Library {
    var books: [Book] = []
    var unread: Int { books.filter { !$0.read }.count }      // derived, never stored
}

struct LibraryView: View {
    @State private var library = Library()
    @State private var showOnlyUnread = false

    var body: some View {
        VStack {
            Toggle("Only unread", isOn: $showOnlyUnread)          // $ creates a Binding
            Text("\(library.unread) unread")
            BookList(books: library.books, onlyUnread: showOnlyUnread)
        }
    }
}

struct FilterToggle: View {
    @Binding var isOn: Bool                                    // doesn't own the value
    var body: some View { Toggle("Filter", isOn: $isOn) }
}
```

## Value types make state predictable

Models are usually structs: copying gives an independent value, and SwiftUI can compare old and new versions. Changing a property of a struct stored in `@State` is a *new* value, which triggers an update.

```swift
struct Book: Equatable {
    var title: String
    var read = false
}

struct LibraryState {
    var books: [Book]
    var onlyUnread = false

    // Derived values: computed from the source of truth, never stored separately.
    var visible: [Book] { onlyUnread ? books.filter { !$0.read } : books }
    var summary: String { "\(books.filter(\.read).count)/\(books.count) read" }

    mutating func toggleRead(_ title: String) {
        guard let i = books.firstIndex(where: { $0.title == title }) else { return }
        books[i].read.toggle()
    }
}

var state = LibraryState(books: [Book(title: "Dune"), Book(title: "Emma"), Book(title: "Persuasion")])
let before = state                       // a snapshot: value semantics
state.toggleRead("Emma")
state.onlyUnread = true
print(state.summary, state.visible.map(\.title), before.summary)
```

Storing `unreadCount` as a separate `@State` would let it drift out of sync; computing it from the books can't.

```quiz id=sui-state-q1 type=single skill=sui-state
? A child view needs to flip a Bool that the parent owns. What does the child declare?
+ `@Binding var isOn: Bool`
- `@State var isOn: Bool`
- `let isOn: Bool`
- `@Environment var isOn: Bool`
> A binding gives read-write access to someone else's state.
```

```quiz id=sui-state-q2 type=predict skill=sui-state lang=swift
? What does this print?
~~~
struct Counter { var value = 0 }
var a = Counter()
var b = a
b.value += 5
a.value += 1
print(a.value, b.value)
~~~
= 1 5
> Structs are copied on assignment, so a and b change independently.
```

```exercise
sui-ex-state
```

> [!SUMMARY]
> - One source of truth per piece of data; views read it and re-render on change.
> - `@State` owns, `@Binding` borrows, `@Observable` classes share models.
> - Prefer structs and computed (derived) properties over duplicated state.
