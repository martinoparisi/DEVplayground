---
id: sui-ex-identifiable
title: Lists with stable identity
kind: write
difficulty: intermediate
runtime: swift
lesson: sui-lists
skills: sui-lists
---
## Description
Implement the operations a SwiftUI `List` performs, using identity rather than positions:

- `remove(atOffsets:)` removes the items at the given indexes (like `.onDelete`, which passes an `IndexSet` — here a `Set<Int>`);
- `move(fromOffsets:toOffset:)` moves the items at the given indexes so they end up before the item currently at `toOffset` (like `.onMove`; `toOffset` may equal `count`);
- `toggle(id:)` flips `done` of the task with that id (and does nothing if it no longer exists).

## Objective
Manipulate identified collections the way List editing does.

## Starter
```swift
struct Task: Identifiable {
    let id: Int
    var title: String
    var done = false
}

struct TaskList {
    var tasks: [Task]

    mutating func remove(atOffsets offsets: Set<Int>) {}
    mutating func move(fromOffsets offsets: Set<Int>, toOffset destination: Int) {}
    mutating func toggle(id: Int) {}
}
```

## Solution
```swift
struct Task: Identifiable {
    let id: Int
    var title: String
    var done = false
}

struct TaskList {
    var tasks: [Task]

    mutating func remove(atOffsets offsets: Set<Int>) {
        for index in offsets.sorted(by: >) where tasks.indices.contains(index) { tasks.remove(at: index) }
    }

    mutating func move(fromOffsets offsets: Set<Int>, toOffset destination: Int) {
        let moving = offsets.sorted().filter { tasks.indices.contains($0) }.map { tasks[$0] }
        let before = destination - offsets.filter { $0 < destination }.count
        for index in offsets.sorted(by: >) where tasks.indices.contains(index) { tasks.remove(at: index) }
        tasks.insert(contentsOf: moving, at: max(0, min(before, tasks.count)))
    }

    mutating func toggle(id: Int) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].done.toggle()
    }
}
```

## Explanation
Removing from the highest index down keeps the remaining indexes valid. For moves, the destination refers to the array *before* removal, so it shifts left by the number of moved items that were above it. `toggle` looks the task up by id, so it still works after the list was reordered.

## Hints
1. Remove indexes in descending order.
2. For `move`, collect the moving items first, compute the adjusted destination, remove, then insert.
3. `firstIndex(where: { $0.id == id })` finds an item by identity.

## Tests
```test name="Delete, move, toggle"
@@append
var list = TaskList(tasks: (1...5).map { Task(id: $0, title: "T\($0)") })
list.remove(atOffsets: [0, 2])
print(list.tasks.map(\.id))
list.move(fromOffsets: [0], toOffset: 3)
print(list.tasks.map(\.id))
list.move(fromOffsets: [1, 2], toOffset: 0)
print(list.tasks.map(\.id))
list.toggle(id: 5)
list.toggle(id: 1)
print(list.tasks.filter(\.done).map(\.id))
@@expect
[2, 4, 5]
[4, 5, 2]
[5, 2, 4]
[5]
```
