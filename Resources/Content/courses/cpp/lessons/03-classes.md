## Classes bundle data with behaviour

A `class` groups **private** data with **public** member functions that keep it valid. The constructor establishes the invariant; methods preserve it.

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

- The **member initializer list** (`: celsius_(celsius)`) initialises fields before the body runs.
- `const` after a method means "does not modify the object" — you can call it on `const` objects.
- `explicit` stops accidental conversions such as `Temperature t = 5;`.

## RAII: resources follow object lifetime

C++ has no garbage collector. Instead, every object has a **destructor** (`~ClassName`) that runs automatically when the object goes out of scope — even when an exception is thrown. **RAII** (Resource Acquisition Is Initialization) uses this to manage files, locks and memory:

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

Destruction happens in reverse order of construction. `std::string`, `std::vector`, `std::ifstream` and smart pointers are all RAII types: you never call `free` or `close` yourself.

```quiz id=cpp-classes-q1 type=predict skill=cpp-classes lang=cpp
? What does this print?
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
> `b` dies at the end of its inner block; when `run` returns, `c` and then `a` are destroyed — reverse order of construction.
```

```quiz id=cpp-classes-q2 type=truefalse skill=cpp-classes
? A destructor still runs when an exception leaves the scope where the object lives.
= true
> Stack unwinding destroys every fully constructed local object — the foundation of RAII.
```

```exercise
cpp-ex-bank-account
```

> [!SUMMARY]
> - Keep data private and validate it in constructors and methods.
> - Mark non-modifying methods `const`; use member initializer lists.
> - Destructors run automatically: RAII ties resources to scope.
