## Array, dizionari e set

Le tre collezioni principali di Swift sono **tipi valore**: assegnarne una a un'altra variabile la copia (in modo efficiente, solo quando viene modificata).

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

La lettura da un dizionario restituisce un **optional**, perché la chiave potrebbe mancare. Dizionari e set non hanno ordine: ordinali quando li stampi.

## Closure

Una **closure** è una funzione senza nome. Le collezioni accettano closure per trasformare i dati. Swift ti permette di abbreviarle passo dopo passo:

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

Le closure **catturano** le variabili dell'ambito circostante:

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
? Che cosa stampa?
~~~
let words = ["kiwi", "apple", "fig", "banana"]
let result = words.filter { $0.count > 3 }.map { $0.uppercased() }.sorted()
print(result.joined(separator: "-"))
~~~
= APPLE-BANANA-KIWI
> "fig" viene filtrato; gli altri vengono messi in maiuscolo e ordinati alfabeticamente.
```

```quiz id=swift-coll-q2 type=single skill=swift-collections
? Qual è il tipo di `["a": 1]["b"]`?
+ `Int?`
- `Int`
- `String?`
- Va in crash a runtime
> Le ricerche nei dizionari restituiscono un optional perché la chiave potrebbe mancare.
```

```exercise
swift-ex-inventory
```

> [!SUMMARY]
> - Array, dizionari e set sono tipi valore; le ricerche nei dizionari sono optional.
> - `map`, `filter`, `reduce`, `compactMap` e `sorted` accettano closure.
> - `$0` indica il primo argomento di una closure; le closure catturano le variabili circostanti.
