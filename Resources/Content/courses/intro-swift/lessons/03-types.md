## Structs: value types

Most Swift types — `Int`, `String`, `Array` — are **structs**, and your own data should usually be a struct too. Structs are copied on assignment, so no other code can change your copy behind your back. Methods that modify a struct are marked `mutating`.

```swift
import Foundation

struct Money: CustomStringConvertible {
    private(set) var cents: Int

    init(euros: Int, cents: Int = 0) {
        self.cents = euros * 100 + cents
    }

    mutating func add(_ other: Money) {
        cents += other.cents
    }

    var description: String { String(format: "€%d.%02d", cents / 100, cents % 100) }
}

var wallet = Money(euros: 10)
let snapshot = wallet          // a copy
wallet.add(Money(euros: 2, cents: 50))
print(wallet, snapshot)
```

`String(format:)` comes from Foundation, hence the `import`. Conforming to `CustomStringConvertible` (a `description` property) controls how `print` shows the value.

Classes, by contrast, are **reference types**: two variables can point to the same object. Use classes when you need shared identity (a network connection, a view controller).

## Enums with associated values

Enums list the cases of a value, and each case can carry its own data. `switch` must be exhaustive:

```swift
enum Payment {
    case cash
    case card(last4: String)
    case transfer(iban: String, instant: Bool)

    var label: String {
        switch self {
        case .cash: return "cash"
        case .card(let last4): return "card •••• \(last4)"
        case .transfer(_, true): return "instant transfer"
        case .transfer(let iban, false): return "transfer from \(iban.prefix(4))"
        }
    }
}

for p in [Payment.cash, .card(last4: "4242"), .transfer(iban: "IT60X054", instant: false)] {
    print(p.label)
}
```

## Protocols and extensions

A **protocol** describes required properties and methods; structs, enums and classes **adopt** it. **Extensions** add functionality to any type — even ones you don't own — and can provide default implementations for protocols:

```swift
protocol Shape {
    var area: Double { get }
    var name: String { get }
}

extension Shape {
    func describe() -> String { "\(name) with area \((area * 100).rounded() / 100)" }
}

struct Circle: Shape {
    var radius: Double
    var area: Double { .pi * radius * radius }
    var name: String { "circle" }
}

struct Square: Shape {
    var side: Double
    var area: Double { side * side }
    var name: String { "square" }
}

let shapes: [any Shape] = [Circle(radius: 1), Square(side: 3)]
shapes.forEach { print($0.describe()) }

extension Int {
    var isEven: Bool { self % 2 == 0 }
}
print(4.isEven, 7.isEven)
```

```quiz id=swift-types-q1 type=predict skill=swift-types lang=swift
? What does this print?
~~~
struct Counter { var value = 0 }
final class Box { var value = 0 }

var a = Counter()
var b = a
b.value += 1
let c = Box()
let d = c
d.value += 1
print(a.value, b.value, c.value, d.value)
~~~
= 0 1 1 1
> Structs are copied; classes are shared references.
```

```quiz id=swift-types-q2 type=truefalse skill=swift-types
? A `switch` over an enum without `default` must handle every case or it won't compile.
= true
> Exhaustiveness checking makes adding a new case safe.
```

```exercise
swift-ex-shapes
```

> [!SUMMARY]
> - Prefer structs (value semantics); use `mutating` for changing methods.
> - Enums with associated values model alternatives; `switch` is exhaustive.
> - Protocols define capabilities; extensions add behaviour and defaults.
