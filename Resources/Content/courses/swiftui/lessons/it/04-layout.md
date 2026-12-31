## Stack, spacer e frame

Il layout di SwiftUI è una negoziazione: un genitore propone una dimensione, il figlio sceglie la propria e il genitore lo posiziona. Gli strumenti di base:

- `HStack`, `VStack`, `ZStack` (sovrapposizione), `Grid`, e le varianti lazy per i contenuti lunghi da scorrere;
- `Spacer()` prende lo spazio libero in uno stack;
- `.frame(width:height:alignment:)` e `.frame(maxWidth: .infinity)` propongono dimensioni;
- `.padding()`, `.offset()`, `.overlay()`, `.background()`.

```swift norun
HStack {
    Image(systemName: "book.fill").font(.largeTitle)
    VStack(alignment: .leading) {
        Text("Dune").font(.headline)
        Text("Frank Herbert").font(.subheadline).foregroundStyle(.secondary)
    }
    Spacer()
    Text("4.6 ★")
}
.padding()
.frame(maxWidth: .infinity)
.background(.blue.opacity(0.1), in: .rect(cornerRadius: 12))
```

## L'ordine dei modificatori conta

Ogni modificatore **avvolge** la view a cui è applicato, quindi `.padding().background(.yellow)` colora l'area con il padding, mentre `.background(.yellow).padding()` colora solo dietro il testo e aggiunge spazio trasparente all'esterno. Pensare ai modificatori come involucri annidati spiega la maggior parte delle sorprese di layout:

```swift
protocol View { func render() -> String }

struct Text: View {
    let content: String
    init(_ content: String) { self.content = content }
    func render() -> String { content }
}

struct Padding: View { let child: View; func render() -> String { "[ \(child.render()) ]" } }
struct Background: View { let child: View; let color: String; func render() -> String { "\(color)(\(child.render()))" } }

extension View {
    func padding() -> View { Padding(child: self) }
    func background(_ color: String) -> View { Background(child: self, color: color) }
}

print(Text("Hi").padding().background("yellow").render())   // the yellow includes the padding
print(Text("Hi").background("yellow").padding().render())   // the padding sits outside the yellow
```

## Dal playground all'app

Le app SwiftUI si costruiscono in **Xcode**: File › New › Project › App crea una `@main struct MyApp: App` con un `WindowGroup`. Il canvas mostra le `#Preview` in tempo reale mentre scrivi; ⌘R esegue l'app in un simulatore o sul tuo Mac. Per le app iPhone su un dispositivo ti serve un Apple ID (provisioning gratuito) o un account sviluppatore a pagamento per la distribuzione.

```swift norun
import SwiftUI

@main
struct ReadingListApp: App {
    @State private var library = Library()
    var body: some Scene {
        WindowGroup {
            LibraryView().environment(library)
        }
    }
}
```

> [!NOTE] Perché gli esempi SwiftUI qui non si possono eseguire
> SwiftUI disegna tramite il sistema di finestre dell'app, e le macro Swift come `@Observable` e `#Preview` eseguono un plugin del compilatore che rifiuta di avviarsi dentro la sandbox di Dev Playground. Gli esercizi quindi fanno pratica sullo Swift sottostante — che è la parte che si trasferisce direttamente nei tuoi progetti Xcode.

```quiz id=sui-layout-q1 type=single skill=sui-layout
? Quale codice dà a un testo uno sfondo rosso che include 16 punti di padding attorno?
+ `Text("Hi").padding(16).background(.red)`
- `Text("Hi").background(.red).padding(16)`
- `Text("Hi").padding(16).foregroundStyle(.red)`
> Lo sfondo avvolge la view che ha già il padding.
```

```quiz id=sui-layout-q2 type=single skill=sui-layout
? In un HStack con un Text, uno Spacer e un Text, dove va lo spazio libero?
+ Allo Spacer, che spinge i testi verso i bordi
- In parti uguali attorno a ogni view
- Al primo Text
> Lo Spacer è flessibile e assorbe lo spazio rimanente.
```

```exercise
sui-ex-modifiers
```

> [!SUMMARY]
> - Stack, Spacer, frame e padding coprono la maggior parte dei layout; i genitori propongono, i figli scelgono.
> - I modificatori avvolgono le view, quindi il loro ordine cambia il risultato.
> - Le app partono da `@main struct …: App` in Xcode, con anteprime in tempo reale e simulatori.
