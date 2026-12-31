## let and var

Swift distinguishes constants (`let`) from variables (`var`). Prefer `let`; the compiler tells you when something should be `var`.

```swift
let name = "Ada"          // String, inferred
var lessons = 15
lessons += 1
let hours: Double = 4.5   // explicit annotation
let scores = [92, 78, 85] // [Int]
print("\(name): \(lessons) lessons, \(hours) h, best \(scores.max()!)")
```

`\(...)` interpolates values into strings. Types are inferred but strict: `lessons + hours` won't compile without converting one side (`Double(lessons) + hours`).

## Optionals

A value that may be missing has an **optional** type, written `T?`. You must unwrap it before use, so "nil" crashes are caught by the compiler instead of in production:

```swift
let input = "42"
let number: Int? = Int(input)        // nil if the text isn't a number

if let number {
    print("doubled:", number * 2)
}

let missing = Int("forty-two")
print("with default:", missing ?? 0)

func describe(_ text: String) -> String {
    guard let value = Int(text) else {
        return "\(text) is not a number"
    }
    return "\(value) is \(value.isMultiple(of: 2) ? "even" : "odd")"
}
print(describe("7"), "|", describe("x"))
```

- `if let x { }` runs only when the optional has a value.
- `guard let … else { return }` exits early otherwise, keeping the main path unindented.
- `??` supplies a default.
- `!` force-unwraps and **crashes** on nil — use it only when nil is truly impossible.

```quiz id=swift-intro-q1 type=predict skill=swift-basics lang=swift
? What does this print?
~~~
let values = ["3", "x", "4"]
let numbers = values.compactMap { Int($0) }
print(numbers.reduce(0, +), Int("x") ?? -1)
~~~
= 7 -1
> `compactMap` drops the nils produced by failed conversions; `??` supplies -1 for the invalid one.
```

## Functions

Parameters have **argument labels** used at the call site, which makes calls read like sentences. `_` removes a label:

```swift
func greet(_ name: String, from city: String = "Rome") -> String {
    "Hello \(name) from \(city)!"
}

print(greet("Ada"))
print(greet("Linus", from: "Helsinki"))
```

A single-expression body returns its value implicitly.

## Value types

`struct`s are **value types**: assigning copies them, so changes to the copy don't affect the original — a major source of safety in Swift:

```swift
struct Point {
    var x: Int
    var y: Int
}

var a = Point(x: 1, y: 2)
var b = a
b.x = 10
print(a.x, b.x)
```

```quiz id=swift-intro-q2 type=single skill=swift-basics
? What happens when you force-unwrap (`!`) an optional that is nil?
+ The program crashes at runtime
- It returns 0
- It returns an empty string
> Force unwrapping asserts a value exists; prefer `if let`, `guard let` or `??`.
```

```quiz id=swift-intro-q3 type=truefalse skill=swift-basics
? After `var b = a` where `a` is a struct, changing `b.x` also changes `a.x`.
= false
> Structs are copied on assignment.
```

```exercise
swift-ex-parse-scores
```

> [!SUMMARY]
> - `let` for constants, `var` for variables; types are inferred and strict.
> - Optionals (`T?`) model missing values; unwrap with `if let`, `guard let`, `??`.
> - Functions use argument labels; structs are copied on assignment.
