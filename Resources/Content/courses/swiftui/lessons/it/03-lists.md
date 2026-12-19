## Liste dai dati

`List` (e `ForEach` dentro qualsiasi contenitore) trasforma una collezione in righe. Ogni elemento ha bisogno di un'**identità stabile** perché SwiftUI possa capire quale riga è quale quando i dati cambiano — per animare inserimenti e cancellazioni e per mantenere lo stato di ogni riga.

```swift norun
struct Task: Identifiable {
    let id = UUID()
    var title: String
    var done = false
}

struct TasksView: View {
    @State private var tasks = [Task(title: "Write tests"), Task(title: "Ship it")]

    var body: some View {
        NavigationStack {
            List {
                ForEach($tasks) { $task in                   // bindings to each element
                    Toggle(task.title, isOn: $task.done)
                }
                .onDelete { tasks.remove(atOffsets: $0) }
                .onMove { tasks.move(fromOffsets: $0, toOffset: $1) }
            }
            .navigationTitle("Tasks")
            .toolbar { EditButton() }
        }
    }
}
```

> [!MISTAKE] Identità basata sull'indice
> `ForEach(0..<tasks.count, id: \.self)` identifica le righe per posizione. Cancella la prima attività e ogni riga «diventa» un'altra, rompendo le animazioni e lo stato delle singole righe. Usa modelli `Identifiable` con id stabili.

## Navigazione

`NavigationStack` gestisce una pila di schermate. `NavigationLink(value:)` inserisce un valore nella pila, e `.navigationDestination(for:)` decide quale view lo mostra. Poiché la pila può essere legata a un array `path`, la navigazione è solo stato — puoi andare avanti, tornare indietro o fare deep link cambiando un array.

```swift norun
@State private var path: [Task.ID] = []

NavigationStack(path: $path) {
    List(tasks) { task in NavigationLink(task.title, value: task.id) }
        .navigationDestination(for: Task.ID.self) { id in TaskDetail(id: id) }
}
// path.append(someID) pushes; path.removeLast() pops; path = [] goes back to the root.
```

## L'identità nello Swift semplice

`Identifiable` è un normale protocollo (`var id: ID { get }`), e le operazioni sulle liste si comportano così:

```swift
import Foundation

struct Task: Identifiable, Equatable {
    let id: Int
    var title: String
}

var tasks = [Task(id: 1, title: "Design"), Task(id: 2, title: "Build"), Task(id: 3, title: "Test")]
let selected = tasks[1].id                         // remember the row by identity, not position

tasks.remove(at: 0)                                // like .onDelete
tasks.insert(Task(id: 4, title: "Plan"), at: 0)
let position = tasks.firstIndex { $0.id == selected }
print(tasks.map(\.title), "selected is still", tasks[position!].title, "now at index", position!)

var path: [Task.ID] = []
path.append(3); path.append(2)                     // push two screens
path.removeLast()                                  // back
print("navigation path:", path)
```

```quiz id=sui-lists-q1 type=single skill=sui-lists
? Perché `UUID()` (o un id del database) è un buon `id` per gli elementi di una lista, e l'indice dell'array uno cattivo?
+ L'id resta lo stesso quando gli elementi vengono inseriti, cancellati o spostati; un indice cambia
- Gli UUID si disegnano più velocemente
- SwiftUI vieta gli interi come id
> L'identità deve seguire l'elemento, non la sua posizione.
```

```quiz id=sui-lists-q2 type=truefalse skill=sui-lists
? Con `NavigationStack(path: $path)`, impostare `path = []` riporta alla schermata principale.
= true
> L'array path è lo stato della navigazione.
```

```exercise
sui-ex-identifiable
```

> [!SUMMARY]
> - `List`/`ForEach` mostrano collezioni; i modelli sono conformi a `Identifiable` con id stabili.
> - `onDelete`/`onMove` corrispondono a operazioni sugli array.
> - `NavigationStack` + `navigationDestination` rendono la navigazione una funzione di un array path.
