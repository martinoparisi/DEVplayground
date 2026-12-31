## Struct: tipi valore

La maggior parte dei tipi di Swift — `Int`, `String`, `Array` — sono **struct**, e di solito anche i tuoi dati dovrebbero esserlo. Le struct vengono copiate all'assegnazione, quindi nessun altro codice può cambiare la tua copia alle tue spalle. I metodi che modificano una struct sono marcati `mutating`.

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

`String(format:)` viene da Foundation, da qui l'`import`. Conformarsi a `CustomStringConvertible` (una proprietà `description`) controlla come `print` mostra il valore.

Le classi, invece, sono **tipi riferimento**: due variabili possono puntare allo stesso oggetto. Usa le classi quando ti serve un'identità condivisa (una connessione di rete, un view controller).

## Enum con valori associati

Gli enum elencano i casi di un valore, e ogni caso può portare con sé i propri dati. Lo `switch` deve essere esaustivo:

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

## Protocolli ed estensioni

Un **protocollo** descrive proprietà e metodi richiesti; struct, enum e classi lo **adottano**. Le **estensioni** aggiungono funzionalità a qualsiasi tipo — anche a quelli che non sono tuoi — e possono fornire implementazioni predefinite per i protocolli:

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
? Che cosa stampa?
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
> Le struct vengono copiate; le classi sono riferimenti condivisi.
```

```quiz id=swift-types-q2 type=truefalse skill=swift-types
? Uno `switch` su un enum senza `default` deve gestire ogni caso, altrimenti non compila.
= true
> Il controllo di esaustività rende sicura l'aggiunta di un nuovo caso.
```

```exercise
swift-ex-shapes
```

> [!SUMMARY]
> - Preferisci le struct (semantica di valore); usa `mutating` per i metodi che modificano.
> - Gli enum con valori associati modellano alternative; lo `switch` è esaustivo.
> - I protocolli definiscono capacità; le estensioni aggiungono comportamento e valori predefiniti.
