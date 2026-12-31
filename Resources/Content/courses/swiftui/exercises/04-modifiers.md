---
id: sui-ex-modifiers
title: Modifiers wrap views
kind: write
difficulty: intermediate
runtime: swift
lesson: sui-layout
skills: sui-layout
---
## Description
Model SwiftUI's modifier system to compute **sizes**. A `Shape` protocol has `func size() -> (width: Int, height: Int)`.

- `Box(width:height:)` has a fixed size;
- `padding(_ amount: Int)` returns a wrapper that adds `amount` on every side;
- `frame(width: Int?, height: Int?)` returns a wrapper whose size is the given value where not nil, otherwise the child's;
- `border()` returns a wrapper adding 1 on every side.

Implement them in a protocol extension so they can be chained in any order: `Box(width: 10, height: 5).padding(2).frame(width: 30, height: nil)`.

## Objective
See why modifier order changes layout: each modifier wraps the result of the previous ones.

## Starter
```swift
protocol Shape {
    func size() -> (width: Int, height: Int)
}

struct Box: Shape {
    let width: Int
    let height: Int
    func size() -> (width: Int, height: Int) { (width, height) }
}
```

## Solution
```swift
protocol Shape {
    func size() -> (width: Int, height: Int)
}

struct Box: Shape {
    let width: Int
    let height: Int
    func size() -> (width: Int, height: Int) { (width, height) }
}

struct Padded: Shape {
    let child: any Shape
    let amount: Int
    func size() -> (width: Int, height: Int) {
        let s = child.size()
        return (s.width + 2 * amount, s.height + 2 * amount)
    }
}

struct Framed: Shape {
    let child: any Shape
    let width: Int?
    let height: Int?
    func size() -> (width: Int, height: Int) {
        let s = child.size()
        return (width ?? s.width, height ?? s.height)
    }
}

extension Shape {
    func padding(_ amount: Int) -> any Shape { Padded(child: self, amount: amount) }
    func frame(width: Int?, height: Int?) -> any Shape { Framed(child: self, width: width, height: height) }
    func border() -> any Shape { Padded(child: self, amount: 1) }
}
```

## Explanation
Every modifier returns a new shape that holds the previous one, so `a.padding(2).border()` measures the border around the padding, while `a.border().padding(2)` measures the padding around the border — the same reason `.padding().background()` and `.background().padding()` look different in SwiftUI.

## Hints
1. Create wrapper structs (`Padded`, `Framed`) holding `child: any Shape`.
2. Each wrapper's `size()` asks its child first, then adjusts.
3. Add the modifiers in `extension Shape` returning `any Shape`.

## Tests
```test name="Order matters"
@@append
let base = Box(width: 10, height: 5)
let a = base.padding(2).frame(width: 30, height: nil).size()
let b = base.frame(width: 30, height: nil).padding(2).size()
let c = base.border().padding(3).frame(width: nil, height: 40).size()
print(a.width, a.height, b.width, b.height, c.width, c.height)
@@expect
30 9 34 9 18 40
```
