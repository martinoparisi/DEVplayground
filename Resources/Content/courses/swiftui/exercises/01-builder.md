---
id: sui-ex-builder
title: Your own result builder
kind: write
difficulty: intermediate
runtime: swift
lesson: sui-views
skills: sui-views
---
## Description
Complete the `@resultBuilder` called `HTMLBuilder` so that the `div` function in the tests can contain strings, `if` (with and without `else`) and `for` loops — exactly the features `@ViewBuilder` supports. Each element is a `String`; the builder collects them into `[String]`.

You need `buildBlock`, `buildExpression`, `buildOptional`, `buildEither(first:)`, `buildEither(second:)` and `buildArray`.

## Objective
Understand how SwiftUI's `@ViewBuilder` turns statements into values.

## Starter
```swift
@resultBuilder
enum HTMLBuilder {
    static func buildBlock(_ parts: String...) -> [String] { parts }
}

func div(@HTMLBuilder _ content: () -> [String]) -> String {
    "<div>" + content().joined() + "</div>"
}
```

## Solution
```swift
@resultBuilder
enum HTMLBuilder {
    static func buildBlock(_ parts: [String]...) -> [String] { parts.flatMap { $0 } }
    static func buildExpression(_ element: String) -> [String] { [element] }
    static func buildOptional(_ part: [String]?) -> [String] { part ?? [] }
    static func buildEither(first part: [String]) -> [String] { part }
    static func buildEither(second part: [String]) -> [String] { part }
    static func buildArray(_ parts: [[String]]) -> [String] { parts.flatMap { $0 } }
}

func div(@HTMLBuilder _ content: () -> [String]) -> String {
    "<div>" + content().joined() + "</div>"
}
```

## Explanation
`buildExpression` wraps each string in an array so every statement has the same type; `buildBlock` concatenates them. An `if` without `else` becomes `buildOptional`, `if/else` becomes `buildEither`, and a `for` loop produces one array per iteration that `buildArray` flattens.

## Hints
1. Make every partial result a `[String]`; `buildExpression` converts a single `String`.
2. `buildBlock(_ parts: [String]...)` flattens.
3. Add `buildOptional`, both `buildEither` methods and `buildArray`.

## Tests
```test name="Statements, conditions and loops"
@@append
let loggedIn = true
let items = ["a", "b"]
print(div {
    "<h1>Shop</h1>"
    if loggedIn {
        "<p>Welcome back</p>"
    } else {
        "<p>Sign in</p>"
    }
    if items.isEmpty {
        "<p>Empty</p>"
    }
    for item in items {
        "<li>\(item)</li>"
    }
})
@@expect
<div><h1>Shop</h1><p>Welcome back</p><li>a</li><li>b</li></div>
```
