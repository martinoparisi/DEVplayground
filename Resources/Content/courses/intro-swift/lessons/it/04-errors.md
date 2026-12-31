## Funzioni che lanciano errori

Le funzioni Swift che possono fallire sono marcate `throws`. Gli errori di solito sono enum conformi a `Error`. Chi chiama deve riconoscere la possibilità con `try`, dentro `do`/`catch`:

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

`try?` trasforma un errore lanciato in `nil` (comodo insieme a `??`), e `try!` va in crash se si verifica un errore — solo per le cose che davvero non possono fallire.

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

Le funzioni e i tipi generici funzionano con qualsiasi tipo che soddisfi i loro **vincoli**:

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

`T: Comparable` significa «qualsiasi tipo che supporti `<`»; `Array<Element>` e `Dictionary<Key, Value>` della libreria standard sono tipi generici proprio come `Stack`.

```quiz id=swift-err-q1 type=predict skill=swift-errors lang=swift
? Che cosa stampa?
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
> `try?` produce un optional: 10 per il successo, nil (poi 0) per l'errore.
```

```quiz id=swift-err-q2 type=single skill=swift-errors
? Quale vincolo permette a una funzione generica di usare `==` sui suoi valori?
+ `T: Equatable`
- `T: Any`
- `T: Codable`
- Non serve nessun vincolo
> L'uguaglianza è disponibile solo sui tipi conformi a Equatable.
```

```exercise
swift-ex-tickets
```

> [!SUMMARY]
> - Marca con `throws` le funzioni che possono fallire; chiamale con `try` dentro `do`/`catch`.
> - `try?` trasforma gli errori in nil; `try!` va in crash — usalo con parsimonia.
> - I generics con vincoli (`T: Comparable`) scrivono il codice una volta per molti tipi.
