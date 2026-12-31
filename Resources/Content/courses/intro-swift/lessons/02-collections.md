## Arrays, dictionaries and sets

Swift's three core collections are **value types**: assigning one to another variable copies it (efficiently, only when modified).

```swift
var scores = [72, 91, 85]
scores.append(64)
scores += [99]
print(scores.count, scores.first ?? 0, scores.max() ?? 0)

var capitals = ["Italy": "Rome", "France": "Paris"]
capitals["Spain"] = "Madrid"
if let city = capitals["Italy"] {
    print("Italy → \(city)")
}
print(capitals["Germany", default: "unknown"])

let tags: Set = ["swift", "ios", "swift", "server"]
print(tags.count, tags.contains("ios"))
for (country, city) in capitals.sorted(by: { $0.key < $1.key }) {
    print(country, city)
}
```

Reading a dictionary returns an **optional**, because the key may be missing. Dictionaries and sets are unordered: sort them when you print.

## Closures

A **closure** is a function without a name. Collections take closures to transform data. Swift lets you shorten them step by step:

```swift
let numbers = [5, 3, 8, 1, 9, 2]

let doubledLong = numbers.map({ (n: Int) -> Int in return n * 2 })
let doubled = numbers.map { $0 * 2 }                 // trailing closure + shorthand argument
let evens = numbers.filter { $0.isMultiple(of: 2) }
let total = numbers.reduce(0, +)                      // an operator is a function too
let sortedDesc = numbers.sorted(by: >)
let labels = numbers.compactMap { $0 > 4 ? "big \($0)" : nil }   // drops the nils

print(doubledLong == doubled, evens, total, sortedDesc)
print(labels)
```

Closures **capture** variables from the surrounding scope:

```swift
func makeCounter() -> () -> Int {
    var count = 0
    return {
        count += 1
        return count
    }
}

let next = makeCounter()
print(next(), next(), next())
```

```quiz id=swift-coll-q1 type=predict skill=swift-collections lang=swift
? What does this print?
~~~
let words = ["kiwi", "apple", "fig", "banana"]
let result = words.filter { $0.count > 3 }.map { $0.uppercased() }.sorted()
print(result.joined(separator: "-"))
~~~
= APPLE-BANANA-KIWI
> "fig" is filtered out; the rest are upper-cased and sorted alphabetically.
```

```quiz id=swift-coll-q2 type=single skill=swift-collections
? What is the type of `["a": 1]["b"]`?
+ `Int?`
- `Int`
- `String?`
- It crashes at runtime
> Dictionary lookups return an optional because the key may be absent.
```

```exercise
swift-ex-inventory
```

> [!SUMMARY]
> - Arrays, dictionaries and sets are value types; dictionary lookups are optional.
> - `map`, `filter`, `reduce`, `compactMap` and `sorted` take closures.
> - `$0` names a closure's first argument; closures capture surrounding variables.
