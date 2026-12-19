---
id: swift-ex-inventory
title: Restock list
kind: write
difficulty: beginner
runtime: swift
lesson: swift-collections
skills: swift-collections
---
## Description
Write `func restock(_ stock: [String: Int], minimum: Int) -> [String]` returning the names of products whose quantity is **below** `minimum`, formatted as `"name (qty)"` and sorted by quantity ascending, then by name.

## Objective
Filter a dictionary, sort with a closure and map to strings.

## Starter
```swift
func restock(_ stock: [String: Int], minimum: Int) -> [String] {
    return Array(stock.keys)
}
```

## Solution
```swift
func restock(_ stock: [String: Int], minimum: Int) -> [String] {
    stock.filter { $0.value < minimum }
        .sorted { ($0.value, $0.key) < ($1.value, $1.key) }
        .map { "\($0.key) (\($0.value))" }
}
```

## Explanation
Filtering a dictionary yields key–value pairs. Comparing tuples `(value, key)` sorts by quantity and then alphabetically in one expression, and `map` formats each pair.

## Hints
1. `stock.filter { $0.value < minimum }` keeps the low items.
2. Tuples compare element by element: `($0.value, $0.key) < ($1.value, $1.key)`.
3. Build the strings with interpolation in `map`.

## Tests
```test name="Low stock"
@@append
print(restock(["apples": 3, "pears": 12, "figs": 0, "kiwis": 3], minimum: 5))
@@expect
["figs (0)", "apples (3)", "kiwis (3)"]
```
```test name="Nothing to restock" hidden
@@append
print(restock(["a": 5], minimum: 5), restock([:], minimum: 1))
@@expect
[] []
```
