## Descrivi, non comandare

SwiftUI è il framework dichiarativo di Apple per le interfacce di iOS, macOS, watchOS, tvOS e visionOS. Non crei un'etichetta per cambiarne poi il testo; scrivi una funzione dallo **stato** a una **descrizione** della UI, e SwiftUI aggiorna lo schermo ogni volta che lo stato cambia.

```swift norun
import SwiftUI

struct ProfileCard: View {
    let name: String
    let lessons: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name).font(.title.bold())
            Text("\(lessons) lessons completed").foregroundStyle(.secondary)
            if lessons >= 10 {
                Label("Streak master", systemImage: "flame.fill").foregroundStyle(.orange)
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

#Preview { ProfileCard(name: "Ada", lessons: 12) }
```

- Una view è una **struct** leggera conforme a `View`; il suo `body` restituisce `some View` (un unico tipo concreto, noto al compilatore).
- Le view sono valori economici ricreati spesso; SwiftUI confronta le descrizioni e aggiorna solo ciò che è cambiato.
- I modificatori (`.padding()`, `.font()`) restituiscono view nuove che avvolgono le precedenti.

## La magia dentro `body`: i result builder

Come può `VStack { Text(…); Text(…); if … { Label(…) } }` contenere un elenco di view diverse e un `if`? La closure viene trasformata da un **result builder** (`@ViewBuilder`). Il compilatore riscrive ogni istruzione in chiamate come `buildBlock`, `buildOptional` e `buildEither`. Puoi scrivere il tuo builder — questo costruisce un elenco di stringhe invece di view:

```swift
@resultBuilder
enum LinesBuilder {
    static func buildBlock(_ parts: [String]...) -> [String] { parts.flatMap { $0 } }
    static func buildExpression(_ line: String) -> [String] { [line] }
    static func buildOptional(_ part: [String]?) -> [String] { part ?? [] }
    static func buildEither(first: [String]) -> [String] { first }
    static func buildEither(second: [String]) -> [String] { second }
    static func buildArray(_ parts: [[String]]) -> [String] { parts.flatMap { $0 } }
}

func page(@LinesBuilder _ content: () -> [String]) -> String {
    content().joined(separator: "\n")
}

let lessons = 12
let badges = ["streak", "night owl"]
print(page {
    "Ada"
    "\(lessons) lessons completed"
    if lessons >= 10 {
        "★ Streak master"
    } else {
        "Keep going!"
    }
    for badge in badges {
        "• \(badge)"
    }
})
```

Il `@ViewBuilder` di SwiftUI fa lo stesso, producendo tipi come `TupleView<(Text, Text, Optional<Label>)>`.

```quiz id=sui-views-q1 type=single skill=sui-views
? Che cosa restituisce il `body` di una view SwiftUI?
+ Una descrizione di view (`some View`) che SwiftUI disegna e confronta
- Un'istanza `UIView` di UIKit che resta sullo schermo
- Niente: disegna direttamente con Core Graphics
> Le view sono valori che descrivono la UI; SwiftUI gestisce il disegno vero e proprio.
```

```quiz id=sui-views-q2 type=truefalse skill=sui-views
? Un'istruzione `if` dentro la closure di un VStack funziona perché la closure è un result builder.
= true
> @ViewBuilder traduce if/else in chiamate a buildOptional/buildEither.
```

```exercise
sui-ex-builder
```

> [!SUMMARY]
> - Le view sono struct con un `body`; SwiftUI le rivaluta quando lo stato cambia.
> - I modificatori avvolgono le view e ne restituiscono di nuove.
> - `@ViewBuilder` è un result builder: le istruzioni diventano chiamate a `buildBlock`/`buildOptional`/`buildEither`/`buildArray`.
