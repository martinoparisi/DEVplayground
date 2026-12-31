## La Standard Template Library

La STL ti dà strutture dati e algoritmi efficienti e collaudati. In C++ raramente servono array grezzi o ordinamenti scritti a mano.

| Contenitore | Usalo per | Ricerca |
|-----------|-----------|--------|
| `std::vector<T>` | un array che cresce (la scelta predefinita) | per indice, O(1) |
| `std::map<K, V>` | coppie chiave → valore ordinate | per chiave, O(log n) |
| `std::unordered_map<K, V>` | chiave → valore, senza ordine | per chiave, O(1) in media |
| `std::set<T>` | valori unici ordinati | O(log n) |

```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>

int main() {
    std::vector<std::string> fruits = {"pear", "apple", "fig"};
    fruits.push_back("kiwi");
    std::cout << fruits.size() << " fruits, first is " << fruits.front() << '\n';

    std::map<std::string, int> stock;
    stock["apple"] = 3;
    stock["pear"] += 5;            // missing keys start at 0
    for (const auto& [name, count] : stock) {   // structured bindings
        std::cout << name << ": " << count << '\n';
    }
}
```

Una `std::map` tiene le chiavi ordinate, quindi scorrerla stampa `apple` prima di `pear` qualunque sia l'ordine di inserimento.

## Algoritmi e lambda

`<algorithm>` lavora su qualsiasi intervallo tramite gli **iteratori** (`begin()`/`end()`). Una **lambda** è una funzione in linea, perfetta per i confronti personalizzati:

```cpp
#include <algorithm>
#include <iostream>
#include <numeric>
#include <string>
#include <vector>

struct Player { std::string name; int score; };

int main() {
    std::vector<Player> players = {{"Ada", 72}, {"Linus", 91}, {"Grace", 85}};
    std::sort(players.begin(), players.end(),
              [](const Player& a, const Player& b) { return a.score > b.score; });
    for (const auto& p : players) std::cout << p.name << ' ' << p.score << '\n';

    int total = std::accumulate(players.begin(), players.end(), 0,
                                [](int sum, const Player& p) { return sum + p.score; });
    auto high = std::count_if(players.begin(), players.end(), [](const Player& p) { return p.score >= 80; });
    std::cout << "total " << total << ", high scorers " << high << '\n';
}
```

Le `[]` sono la **lista di cattura**: `[&limit]` permetterebbe alla lambda di leggere per riferimento una variabile locale `limit`, `[=]` cattura delle copie.

```quiz id=cpp-stl-q1 type=predict skill=cpp-stl lang=cpp
? Che cosa stampa?
~~~
#include <iostream>
#include <map>
int main() {
    std::map<char, int> counts;
    for (char c : std::string("banana")) counts[c]++;
    for (const auto& [c, n] : counts) std::cout << c << n;
    std::cout << '\n';
}
~~~
= a3b1n2
> Le chiavi vengono visitate in ordine: a, b, n.
```

```quiz id=cpp-stl-q2 type=multiple skill=cpp-stl
? Quali affermazioni su `std::vector` sono vere?
+ Memorizza i suoi elementi in modo contiguo in memoria
+ `push_back` può riallocare e spostare gli elementi esistenti
- Accedere a `v[10]` su un vettore di 3 elementi lancia un'eccezione
+ `v.at(10)` su un vettore di 3 elementi lancia `std::out_of_range`
> `operator[]` non controlla i limiti (comportamento indefinito); `at()` sì.
```

> [!MISTAKE] Invalidazione degli iteratori
> Aggiungere elementi a un vettore mentre lo scorri con gli iteratori può invalidarli. Prima raccogli le modifiche, poi applicale.

```exercise
cpp-ex-word-count
```

> [!SUMMARY]
> - `vector` è il contenitore predefinito; `map` tiene le chiavi ordinate.
> - Le funzioni di `<algorithm>` accettano intervalli di iteratori; le lambda le personalizzano.
> - Le structured binding (`auto [k, v]`) spacchettano le coppie in modo ordinato.
