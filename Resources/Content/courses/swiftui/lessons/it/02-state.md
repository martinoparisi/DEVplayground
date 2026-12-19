## Fonte di verità

Ogni dato di un'app SwiftUI dovrebbe avere **un solo** proprietario — la sua fonte di verità. Le view lo leggono, e SwiftUI ridisegna quelle view quando cambia.

| Strumento | Usalo per |
|------|---------|
| `@State private var x` | un valore semplice posseduto da questa view (interruttore, contenuto di un campo di testo) |
| `@Binding var x` | accesso in lettura/scrittura a uno stato posseduto da un genitore (passato come `$x`) |
| `@Observable class Model` | dati condivisi dell'app/del modello; le view che ne leggono le proprietà si aggiornano da sole |
| `@Environment(Model.self)` | iniettare modelli condivisi lungo la gerarchia |

```swift norun
import SwiftUI

@Observable
final class Library {
    var books: [Book] = []
    var unread: Int { books.filter { !$0.read }.count }      // derived, never stored
}

struct LibraryView: View {
    @State private var library = Library()
    @State private var showOnlyUnread = false

    var body: some View {
        VStack {
            Toggle("Only unread", isOn: $showOnlyUnread)          // $ creates a Binding
            Text("\(library.unread) unread")
            BookList(books: library.books, onlyUnread: showOnlyUnread)
        }
    }
}

struct FilterToggle: View {
    @Binding var isOn: Bool                                    // doesn't own the value
    var body: some View { Toggle("Filter", isOn: $isOn) }
}
```

## I tipi valore rendono prevedibile lo stato

I modelli di solito sono struct: copiare dà un valore indipendente, e SwiftUI può confrontare la versione vecchia e quella nuova. Cambiare una proprietà di una struct memorizzata in `@State` è un valore *nuovo*, che provoca un aggiornamento.

```swift
struct Book: Equatable {
    var title: String
    var read = false
}

struct LibraryState {
    var books: [Book]
    var onlyUnread = false

    // Derived values: computed from the source of truth, never stored separately.
    var visible: [Book] { onlyUnread ? books.filter { !$0.read } : books }
    var summary: String { "\(books.filter(\.read).count)/\(books.count) read" }

    mutating func toggleRead(_ title: String) {
        guard let i = books.firstIndex(where: { $0.title == title }) else { return }
        books[i].read.toggle()
    }
}

var state = LibraryState(books: [Book(title: "Dune"), Book(title: "Emma"), Book(title: "Persuasion")])
let before = state                       // a snapshot: value semantics
state.toggleRead("Emma")
state.onlyUnread = true
print(state.summary, state.visible.map(\.title), before.summary)
```

Memorizzare `unreadCount` come `@State` separato lo lascerebbe andare fuori sincrono; calcolarlo dai libri no.

```quiz id=sui-state-q1 type=single skill=sui-state
? Una view figlia deve invertire un Bool che possiede il genitore. Che cosa dichiara la figlia?
+ `@Binding var isOn: Bool`
- `@State var isOn: Bool`
- `let isOn: Bool`
- `@Environment var isOn: Bool`
> Un binding dà accesso in lettura e scrittura allo stato di qualcun altro.
```

```quiz id=sui-state-q2 type=predict skill=sui-state lang=swift
? Che cosa stampa?
~~~
struct Counter { var value = 0 }
var a = Counter()
var b = a
b.value += 5
a.value += 1
print(a.value, b.value)
~~~
= 1 5
> Le struct vengono copiate all'assegnazione, quindi a e b cambiano in modo indipendente.
```

```exercise
sui-ex-state
```

> [!SUMMARY]
> - Una sola fonte di verità per ogni dato; le view la leggono e si ridisegnano quando cambia.
> - `@State` possiede, `@Binding` prende in prestito, le classi `@Observable` condividono i modelli.
> - Preferisci struct e proprietà calcolate (derivate) allo stato duplicato.
