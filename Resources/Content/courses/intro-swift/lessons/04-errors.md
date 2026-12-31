## Throwing functions

Swift functions that can fail are marked `throws`. Errors are usually enums that conform to `Error`. Callers must acknowledge the possibility with `try`, inside `do`/`catch`:

```swift
enum TicketError: Error, Equatable {
    case soldOut
    case tooMany(max: Int)
    case invalidQuantity
}

struct Box {
    private(set) var available: Int

    mutating func buy(_ quantity: Int) throws -> Int {
        guard quantity > 0 else { throw TicketError.invalidQuantity }
        guard available > 0 else { throw TicketError.soldOut }
        guard quantity <= 4 else { throw TicketError.tooMany(max: 4) }
        guard quantity <= available else { throw TicketError.tooMany(max: available) }
        available -= quantity
        return available
    }
}

var office = Box(available: 5)
for request in [2, 9, 3, 0] {
    do {
        let left = try office.buy(request)
        print("bought \(request), \(left) left")
    } catch TicketError.tooMany(let max) {
        print("at most \(max) tickets")
    } catch {
        print("failed: \(error)")
    }
}
```

`try?` converts a thrown error into `nil` (handy with `??`), and `try!` crashes if an error occurs — only for things that truly cannot fail.

```swift
func parseAge(_ text: String) throws -> Int {
    guard let n = Int(text), (0...150).contains(n) else { throw CocoaLikeError.invalid(text) }
    return n
}
enum CocoaLikeError: Error { case invalid(String) }

let ages = ["42", "x", "200"].map { (try? parseAge($0)) ?? -1 }
print(ages)
```

## Generics

Generic functions and types work with any type that satisfies their **constraints**:

```swift
func largest<T: Comparable>(_ items: [T]) -> T? {
    guard var best = items.first else { return nil }
    for item in items where item > best { best = item }
    return best
}

struct Stack<Element> {
    private var items: [Element] = []
    mutating func push(_ item: Element) { items.append(item) }
    mutating func pop() -> Element? { items.popLast() }
    var isEmpty: Bool { items.isEmpty }
}

print(largest([3, 9, 4]) ?? 0, largest(["pear", "apple"]) ?? "", largest([Double]()) as Any)
var stack = Stack<String>()
stack.push("a"); stack.push("b")
print(stack.pop() ?? "", stack.pop() ?? "", stack.isEmpty)
```

`T: Comparable` means "any type that supports `<`"; the standard library's `Array<Element>` and `Dictionary<Key, Value>` are generic types just like `Stack`.

```quiz id=swift-err-q1 type=predict skill=swift-errors lang=swift
? What does this print?
~~~
enum E: Error { case bad }
func check(_ n: Int) throws -> Int {
    if n < 0 { throw E.bad }
    return n * 2
}
let a = try? check(5)
let b = try? check(-1)
print(a ?? 0, b ?? 0)
~~~
= 10 0
> `try?` yields an optional: 10 for the success, nil (then 0) for the error.
```

```quiz id=swift-err-q2 type=single skill=swift-errors
? Which constraint lets a generic function use `==` on its values?
+ `T: Equatable`
- `T: Any`
- `T: Codable`
- No constraint is needed
> Equality is only available on types conforming to Equatable.
```

```exercise
swift-ex-tickets
```

> [!SUMMARY]
> - Mark failing functions `throws`; call them with `try` in `do`/`catch`.
> - `try?` maps errors to nil; `try!` crashes — use sparingly.
> - Generics with constraints (`T: Comparable`) write code once for many types.
