## Il C++ è il C con una cassetta degli attrezzi molto più grande

Il C++ è nato come «C con le classi» ed è cresciuto fino a diventare un linguaggio con una ricca **libreria standard**. Quasi ogni programma C è ancora C++ valido, ma il C++ moderno ha un aspetto ben diverso: usa `std::string` invece di `char*`, contenitori invece di array grezzi, e oggetti che fanno pulizia da soli.

```cpp
#include <iostream>
#include <string>

int main() {
    std::string name = "Ada";
    int year = 1843;
    std::cout << "Hello, " << name << "! Notes published in " << year << ".\n";
    std::cout << "Name length: " << name.size() << '\n';
    return 0;
}
```

- `std::cout << valore` scrive sullo standard output; `<<` si può concatenare e funziona per ogni tipo integrato.
- `std::` è il **namespace** della libreria standard. Nei tutorial vedrai `using namespace std;`; nel codice reale si evita perché porta nell'ambito migliaia di nomi.
- `std::string` gestisce la propria memoria: cresce quando serve e si libera da sola.

## Leggere l'input

`std::cin >> x` legge un valore separato da spazi; `std::getline` legge un'intera riga.

```cpp stdin="Grace 85"
#include <iostream>
#include <string>

int main() {
    std::string name;
    int score;
    if (!(std::cin >> name >> score)) {
        std::cout << "invalid input\n";
        return 1;
    }
    std::cout << name << (score >= 60 ? " passed" : " failed") << '\n';
}
```

Lo stream converte il testo nel tipo della variabile e vale `false` quando la lettura fallisce — controllalo sempre.

## auto, riferimenti e for su intervalli

`auto` lascia dedurre al compilatore un tipo dall'inizializzatore. Un **riferimento** (`T&`) è un altro nome per una variabile esistente — nessuna copia, e le modifiche sono visibili a chi chiama.

```cpp
#include <iostream>
#include <vector>

void doubleAll(std::vector<int>& values) {      // reference: modifies the caller's vector
    for (auto& v : values) v *= 2;
}

int sum(const std::vector<int>& values) {        // const reference: no copy, read-only
    int total = 0;
    for (auto v : values) total += v;
    return total;
}

int main() {
    std::vector<int> numbers = {1, 2, 3};
    doubleAll(numbers);
    std::cout << sum(numbers) << '\n';
}
```

> [!TIP] Regola pratica
> Passa i tipi piccoli (`int`, `double`) per valore, gli oggetti grandi per `const&`, e usa un `&` semplice solo quando la funzione deve modificare l'argomento.

```quiz id=cpp-basics-q1 type=predict skill=cpp-basics lang=cpp
? Che cosa stampa?
~~~
#include <iostream>
void bump(int x) { x += 10; }
void bumpRef(int& x) { x += 10; }
int main() {
    int a = 1, b = 1;
    bump(a);
    bumpRef(b);
    std::cout << a << " " << b << '\n';
}
~~~
= 1 11
> `bump` riceve una copia; `bumpRef` riceve un riferimento a `b` stessa.
```

```quiz id=cpp-basics-q2 type=single skill=cpp-basics
? Quale tipo di parametro evita di copiare un vettore grande **e** impedisce alla funzione di modificarlo?
- `std::vector<int> v`
- `std::vector<int>& v`
+ `const std::vector<int>& v`
- `std::vector<int>* v`
> Un riferimento const si lega all'oggetto di chi chiama senza copiarlo, e il compilatore rifiuta le modifiche.
```

```exercise
cpp-ex-grades
```

> [!SUMMARY]
> - Usa `std::cout`/`std::cin` per l'I/O e `std::string` per il testo.
> - `auto` deduce i tipi; i riferimenti (`&`) sono alias di variabili esistenti.
> - Preferisci `const&` per i parametri grandi di sola lettura e il `for` su intervalli per iterare.
