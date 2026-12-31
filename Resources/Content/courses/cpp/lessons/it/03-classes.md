## Le classi uniscono dati e comportamento

Una `class` raggruppa dati **privati** con funzioni membro **pubbliche** che li mantengono validi. Il costruttore stabilisce l'invariante; i metodi la preservano.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>

class Temperature {
public:
    explicit Temperature(double celsius) : celsius_(celsius) {
        if (celsius < -273.15) throw std::invalid_argument("below absolute zero");
    }
    double celsius() const { return celsius_; }
    double fahrenheit() const { return celsius_ * 9 / 5 + 32; }
    void warm(double delta) { celsius_ += delta; }

private:
    double celsius_;
};

int main() {
    Temperature t(21.5);
    t.warm(1.5);
    std::cout << t.celsius() << " C = " << t.fahrenheit() << " F\n";
    try {
        Temperature impossible(-300);
    } catch (const std::invalid_argument& e) {
        std::cout << "error: " << e.what() << '\n';
    }
}
```

- La **lista di inizializzazione dei membri** (`: celsius_(celsius)`) inizializza i campi prima che venga eseguito il corpo.
- `const` dopo un metodo significa «non modifica l'oggetto» — puoi chiamarlo su oggetti `const`.
- `explicit` impedisce conversioni accidentali come `Temperature t = 5;`.

## RAII: le risorse seguono la vita dell'oggetto

Il C++ non ha un garbage collector. Invece, ogni oggetto ha un **distruttore** (`~NomeClasse`) che viene eseguito automaticamente quando l'oggetto esce dall'ambito — anche quando viene lanciata un'eccezione. **RAII** (Resource Acquisition Is Initialization) sfrutta questo per gestire file, lock e memoria:

```cpp
#include <iostream>
#include <string>

class Trace {
public:
    explicit Trace(std::string name) : name_(std::move(name)) { std::cout << "open " << name_ << '\n'; }
    ~Trace() { std::cout << "close " << name_ << '\n'; }
private:
    std::string name_;
};

int main() {
    Trace outer("outer");
    {
        Trace inner("inner");
        std::cout << "working\n";
    }   // inner is destroyed here
    std::cout << "done\n";
}   // outer is destroyed here
```

La distruzione avviene in ordine inverso rispetto alla costruzione. `std::string`, `std::vector`, `std::ifstream` e gli smart pointer sono tutti tipi RAII: non chiami mai tu `free` o `close`.

```quiz id=cpp-classes-q1 type=predict skill=cpp-classes lang=cpp
? Che cosa stampa?
~~~
#include <iostream>
struct Noisy {
    char id;
    Noisy(char c) : id(c) { std::cout << "+" << id; }
    ~Noisy() { std::cout << "-" << id; }
};
void run() {
    Noisy a('a');
    { Noisy b('b'); }
    Noisy c('c');
}
int main() {
    run();
    std::cout << '\n';
}
~~~
= +a+b-b+c-c-a
> `b` muore alla fine del suo blocco interno; quando `run` termina, vengono distrutti `c` e poi `a` — in ordine inverso rispetto alla costruzione.
```

```quiz id=cpp-classes-q2 type=truefalse skill=cpp-classes
? Un distruttore viene eseguito anche quando un'eccezione esce dall'ambito in cui vive l'oggetto.
= true
> Lo stack unwinding distrugge ogni oggetto locale completamente costruito — la base di RAII.
```

```exercise
cpp-ex-bank-account
```

> [!SUMMARY]
> - Tieni privati i dati e validali nei costruttori e nei metodi.
> - Marca `const` i metodi che non modificano; usa le liste di inizializzazione dei membri.
> - I distruttori vengono eseguiti automaticamente: RAII lega le risorse all'ambito.
