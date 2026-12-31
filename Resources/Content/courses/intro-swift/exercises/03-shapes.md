---
id: swift-ex-shapes
title: Protocol-oriented shapes
kind: write
difficulty: intermediate
runtime: swift
lesson: swift-types
skills: swift-types
---
## Description
Define a protocol `Shape` with `var area: Double { get }` and `var perimeter: Double { get }`, and two structs that adopt it: `Rectangle(width:height:)` and `Circle(radius:)`. Then write `func summary(_ shapes: [any Shape]) -> String` returning the total area and total perimeter rounded to two decimals: `"area 13.14 perimeter 20.28"`.

## Objective
Declare a protocol, adopt it in structs, and work with an array of existential values.

## Starter
```swift
import Foundation

protocol Shape {}

func summary(_ shapes: [any Shape]) -> String {
    "area 0.00 perimeter 0.00"
}
```

## Solution
```swift
import Foundation

protocol Shape {
    var area: Double { get }
    var perimeter: Double { get }
}

struct Rectangle: Shape {
    var width: Double
    var height: Double
    var area: Double { width * height }
    var perimeter: Double { 2 * (width + height) }
}

struct Circle: Shape {
    var radius: Double
    var area: Double { .pi * radius * radius }
    var perimeter: Double { 2 * .pi * radius }
}

func summary(_ shapes: [any Shape]) -> String {
    let area = shapes.reduce(0) { $0 + $1.area }
    let perimeter = shapes.reduce(0) { $0 + $1.perimeter }
    return String(format: "area %.2f perimeter %.2f", area, perimeter)
}
```

## Explanation
Computed properties satisfy the protocol's `{ get }` requirements. `[any Shape]` holds values of different concrete types, and `reduce` sums a property over all of them.

## Hints
1. Add the two `{ get }` requirements to the protocol.
2. Implement them as computed properties in each struct.
3. `shapes.reduce(0) { $0 + $1.area }`, then format with `String(format:)`.

## Tests
```test name="Mixed shapes"
@@append
print(summary([Rectangle(width: 2, height: 5), Circle(radius: 1)]))
@@expect
area 13.14 perimeter 20.28
```
```test name="Empty" hidden
@@append
print(summary([]))
@@expect
area 0.00 perimeter 0.00
```
