---
id: sui-ex-state
title: Derived state
kind: write
difficulty: beginner
runtime: swift
lesson: sui-state
skills: sui-state
---
## Description
A view model stores only the source of truth: `items` and `query`. Add **computed** properties instead of extra stored state:

- `visible`: items whose name contains `query` (case-insensitive; an empty query shows everything), sorted by name;
- `total`: sum of `price * quantity` of **all** items;
- `badge`: `"empty"` when there are no items, otherwise `"N items"` where N is the sum of quantities.

Also add a `mutating func setQuantity(_ name: String, to quantity: Int)` that removes the item when quantity is 0 or less.

## Objective
Derive values from a single source of truth.

## Starter
```swift
struct Item {
    var name: String
    var price: Double
    var quantity: Int
}

struct CartState {
    var items: [Item]
    var query = ""
    var visible: [Item] = []
    var total = 0.0
}
```

## Solution
```swift
struct Item {
    var name: String
    var price: Double
    var quantity: Int
}

struct CartState {
    var items: [Item]
    var query = ""

    var visible: [Item] {
        items.filter { query.isEmpty || $0.name.lowercased().contains(query.lowercased()) }
            .sorted { $0.name < $1.name }
    }

    var total: Double { items.reduce(0) { $0 + $1.price * Double($1.quantity) } }

    var badge: String {
        let count = items.reduce(0) { $0 + $1.quantity }
        return count == 0 ? "empty" : "\(count) items"
    }

    mutating func setQuantity(_ name: String, to quantity: Int) {
        guard let index = items.firstIndex(where: { $0.name == name }) else { return }
        if quantity <= 0 { items.remove(at: index) } else { items[index].quantity = quantity }
    }
}
```

## Explanation
Computed properties can never be out of date: they are recalculated from `items` and `query` whenever SwiftUI reads them. Only the mutating method changes the source of truth.

## Hints
1. Replace the stored `visible` and `total` with computed properties (`var visible: [Item] { … }`).
2. Filter with `lowercased().contains(...)` and sort by name.
3. `setQuantity` finds the index, then removes or updates.

## Tests
```test name="Derived values"
@@append
var state = CartState(items: [Item(name: "Tea", price: 4, quantity: 2), Item(name: "cake", price: 3.5, quantity: 1), Item(name: "Teapot", price: 20, quantity: 1)])
state.query = "TEA"
print(state.visible.map(\.name), state.total, state.badge)
state.setQuantity("Tea", to: 0)
state.query = ""
print(state.visible.map(\.name), state.total, state.badge)
@@expect
["Tea", "Teapot"] 31.5 4 items
["Teapot", "cake"] 23.5 2 items
```
```test name="Empty cart" hidden
@@append
var state = CartState(items: [Item(name: "X", price: 1, quantity: 1)])
state.setQuantity("X", to: -2)
print(state.badge, state.total, state.visible.count)
@@expect
empty 0.0 0
```
