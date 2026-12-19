## Oggetti sull'heap senza `delete`

A volte un oggetto deve sopravvivere all'ambito che lo crea, o la sua dimensione si conosce solo a runtime. Il vecchio C++ usava `new` e `delete`, che perdono memoria quando dimentichi `delete` e vanno in crash quando lo chiami due volte. Il C++ moderno usa gli **smart pointer** di `<memory>`:

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>

struct Shape {
    virtual ~Shape() = default;
    virtual double area() const = 0;          // pure virtual: subclasses must implement it
    virtual std::string name() const = 0;
};

struct Circle : Shape {
    double r;
    explicit Circle(double r) : r(r) {}
    double area() const override { return 3.14159 * r * r; }
    std::string name() const override { return "circle"; }
};

struct Square : Shape {
    double side;
    explicit Square(double s) : side(s) {}
    double area() const override { return side * side; }
    std::string name() const override { return "square"; }
};

int main() {
    std::vector<std::unique_ptr<Shape>> shapes;
    shapes.push_back(std::make_unique<Circle>(1.0));
    shapes.push_back(std::make_unique<Square>(2.0));
    for (const auto& s : shapes) std::cout << s->name() << ": " << s->area() << '\n';
}   // every Shape is deleted automatically
```

- `std::unique_ptr<T>`: esattamente **un** proprietario. Non si può copiare, solo **spostare**. Quando il proprietario viene distrutto, lo è anche l'oggetto.
- `std::shared_ptr<T>`: più proprietari condividono l'oggetto; un contatore di riferimenti lo libera quando sparisce l'ultimo proprietario. Usalo solo quando la proprietà è davvero condivisa.
- `virtual` + `override` danno il polimorfismo a runtime; una classe base con funzioni virtuali ha bisogno di un distruttore virtuale.

## Semantica di spostamento

Copiare un vettore grande copia ogni elemento. **Spostarlo** trasferisce invece il suo buffer interno. `std::move(x)` da solo non sposta nulla — marca `x` come «puoi rubare da me»:

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <utility>
#include <vector>

int main() {
    std::vector<std::string> source = {"a", "b", "c"};
    std::vector<std::string> target = std::move(source);   // O(1): the buffer changes owner
    std::cout << target.size() << " " << source.size() << '\n';

    auto owner = std::make_unique<int>(42);
    auto newOwner = std::move(owner);                      // unique_ptr can only be moved
    std::cout << (owner ? "still owned" : "empty") << " " << *newOwner << '\n';
}
```

Dopo uno spostamento, l'origine è valida ma non specificata (qui: vuota). Non usarla più, se non per assegnarle un nuovo valore.

## Template: codice per qualsiasi tipo

Un **template** permette al compilatore di generare una versione di una funzione o di una classe per ogni tipo con cui la usi. Tutta la STL è costruita così.

```cpp
#include <iostream>
#include <string>

template <typename T>
T largest(const T& a, const T& b) {
    return a < b ? b : a;
}

int main() {
    std::cout << largest(3, 9) << ' ' << largest(2.5, 1.5) << ' ' << largest(std::string("pear"), std::string("apple")) << '\n';
}
```

I template vengono controllati quando vengono istanziati: `largest` funziona per qualsiasi tipo che supporti `<`.

```quiz id=cpp-memory-q1 type=single skill=cpp-memory
? Ti serve un oggetto sull'heap posseduto da un solo membro di una classe. Quale tipo è più adatto?
+ `std::unique_ptr<T>`
- `std::shared_ptr<T>`
- `T*` con `new` nel costruttore
- `std::weak_ptr<T>`
> unique_ptr esprime la proprietà singola e libera automaticamente l'oggetto, senza costi a runtime.
```

```quiz id=cpp-memory-q2 type=predict skill=cpp-memory lang=cpp
? Che cosa stampa?
~~~
#include <iostream>
#include <memory>
int main() {
    auto a = std::make_shared<int>(7);
    auto b = a;
    {
        auto c = a;
        std::cout << a.use_count() << ' ';
    }
    std::cout << a.use_count() << ' ' << *b << '\n';
}
~~~
= 3 2 7
> Tre proprietari dentro il blocco; quando `c` viene distrutto, ne restano due.
```

```exercise
cpp-ex-top-n
```

> [!SUMMARY]
> - Preferisci `std::make_unique`; usa `shared_ptr` solo per una proprietà davvero condivisa.
> - `std::move` trasforma una copia in un trasferimento economico; l'oggetto da cui si è spostato resta più o meno vuoto.
> - I template generano codice specifico per tipo in fase di compilazione.
