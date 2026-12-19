## let e var

Swift distingue le costanti (`let`) dalle variabili (`var`). Preferisci `let`; è il compilatore a dirti quando qualcosa dovrebbe essere `var`.

```swift
let name = "Ada"          // String, inferred
var lessons = 15
lessons += 1
let hours: Double = 4.5   // explicit annotation
let scores = [92, 78, 85] // [Int]
print("\(name): \(lessons) lessons, \(hours) h, best \(scores.max()!)")
```

`\(...)` inserisce valori nelle stringhe. I tipi vengono dedotti ma sono rigidi: `lessons + hours` non compila senza convertire uno dei due lati (`Double(lessons) + hours`).

## Optional

Un valore che può mancare ha un tipo **optional**, scritto `T?`. Devi spacchettarlo prima di usarlo, così i crash da «nil» vengono trovati dal compilatore invece che in produzione:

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

- `if let x { }` viene eseguito solo quando l'optional ha un valore.
- `guard let … else { return }` esce subito in caso contrario, tenendo il percorso principale senza rientri.
- `??` fornisce un valore predefinito.
- `!` spacchetta a forza e **va in crash** su nil — usalo solo quando nil è davvero impossibile.

```quiz id=swift-intro-q1 type=predict skill=swift-basics lang=swift
? Che cosa stampa?
~~~
let values = ["3", "x", "4"]
let numbers = values.compactMap { Int($0) }
print(numbers.reduce(0, +), Int("x") ?? -1)
~~~
= 7 -1
> `compactMap` scarta i nil prodotti dalle conversioni fallite; `??` fornisce -1 per quella non valida.
```

## Funzioni

I parametri hanno delle **etichette degli argomenti** usate nel punto di chiamata, che fanno leggere le chiamate come frasi. `_` toglie un'etichetta:

```swift
func greet(_ name: String, from city: String = "Rome") -> String {
    "Hello \(name) from \(city)!"
}

print(greet("Ada"))
print(greet("Linus", from: "Helsinki"))
```

Un corpo fatto di una sola espressione ne restituisce implicitamente il valore.

## Tipi valore

Le `struct` sono **tipi valore**: l'assegnazione le copia, quindi le modifiche alla copia non toccano l'originale — una grande fonte di sicurezza in Swift:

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
? Che cosa succede quando spacchetti a forza (`!`) un optional che è nil?
+ Il programma va in crash a runtime
- Restituisce 0
- Restituisce una stringa vuota
> Lo spacchettamento forzato afferma che un valore esiste; preferisci `if let`, `guard let` o `??`.
```

```quiz id=swift-intro-q3 type=truefalse skill=swift-basics
? Dopo `var b = a` con `a` una struct, cambiare `b.x` cambia anche `a.x`.
= false
> Le struct vengono copiate all'assegnazione.
```

```exercise
swift-ex-parse-scores
```

> [!SUMMARY]
> - `let` per le costanti, `var` per le variabili; i tipi sono dedotti e rigidi.
> - Gli optional (`T?`) modellano i valori mancanti; spacchettali con `if let`, `guard let`, `??`.
> - Le funzioni usano le etichette degli argomenti; le struct vengono copiate all'assegnazione.
