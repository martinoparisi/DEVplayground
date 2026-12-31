## Lists from data

`List` (and `ForEach` inside any container) turns a collection into rows. Each element needs a **stable identity** so SwiftUI can tell which row is which when the data changes — to animate insertions and deletions and to keep each row's state.

```swift norun
struct Task: Identifiable {
    let id = UUID()
    var title: String
    var done = false
}

struct TasksView: View {
    @State private var tasks = [Task(title: "Write tests"), Task(title: "Ship it")]

    var body: some View {
        NavigationStack {
            List {
                ForEach($tasks) { $task in                   // bindings to each element
                    Toggle(task.title, isOn: $task.done)
                }
                .onDelete { tasks.remove(atOffsets: $0) }
                .onMove { tasks.move(fromOffsets: $0, toOffset: $1) }
            }
            .navigationTitle("Tasks")
            .toolbar { EditButton() }
        }
    }
}
```

> [!MISTAKE] Index-based identity
> `ForEach(0..<tasks.count, id: \.self)` identifies rows by position. Delete the first task and every row "becomes" a different one, breaking animations and per-row state. Use `Identifiable` models with stable ids.

## Navigation

`NavigationStack` manages a stack of screens. `NavigationLink(value:)` pushes a value, and `.navigationDestination(for:)` decides which view shows it. Because the stack can be bound to a `path` array, navigation is just state — you can push, pop or deep-link by changing an array.

```swift norun
@State private var path: [Task.ID] = []

NavigationStack(path: $path) {
    List(tasks) { task in NavigationLink(task.title, value: task.id) }
        .navigationDestination(for: Task.ID.self) { id in TaskDetail(id: id) }
}
// path.append(someID) pushes; path.removeLast() pops; path = [] goes back to the root.
```

## Identity in plain Swift

`Identifiable` is an ordinary protocol (`var id: ID { get }`), and the list operations behave like these:

```swift
import Foundation

struct Task: Identifiable, Equatable {
    let id: Int
    var title: String
}

var tasks = [Task(id: 1, title: "Design"), Task(id: 2, title: "Build"), Task(id: 3, title: "Test")]
let selected = tasks[1].id                         // remember the row by identity, not position

tasks.remove(at: 0)                                // like .onDelete
tasks.insert(Task(id: 4, title: "Plan"), at: 0)
let position = tasks.firstIndex { $0.id == selected }
print(tasks.map(\.title), "selected is still", tasks[position!].title, "now at index", position!)

var path: [Task.ID] = []
path.append(3); path.append(2)                     // push two screens
path.removeLast()                                  // back
print("navigation path:", path)
```

```quiz id=sui-lists-q1 type=single skill=sui-lists
? Why is `UUID()` (or a database id) a good `id` for list items, and the array index a bad one?
+ The id stays the same when items are inserted, deleted or moved; an index changes
- UUIDs render faster
- SwiftUI forbids integers as ids
> Identity must follow the item, not its position.
```

```quiz id=sui-lists-q2 type=truefalse skill=sui-lists
? With `NavigationStack(path: $path)`, setting `path = []` returns to the root screen.
= true
> The path array is the navigation state.
```

```exercise
sui-ex-identifiable
```

> [!SUMMARY]
> - `List`/`ForEach` render collections; models conform to `Identifiable` with stable ids.
> - `onDelete`/`onMove` map to array operations.
> - `NavigationStack` + `navigationDestination` make navigation a function of a path array.
