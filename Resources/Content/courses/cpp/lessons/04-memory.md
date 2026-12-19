## Heap objects without `delete`

Sometimes an object must outlive the scope that creates it, or its size is only known at runtime. Old C++ used `new` and `delete`, which leaks memory when you forget `delete` and crashes when you call it twice. Modern C++ uses **smart pointers** from `<memory>`:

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

- `std::unique_ptr<T>`: exactly **one** owner. It cannot be copied, only **moved**. When the owner is destroyed, so is the object.
- `std::shared_ptr<T>`: several owners share the object; a reference count frees it when the last owner disappears. Use it only when ownership really is shared.
- `virtual` + `override` give runtime polymorphism; a base class with virtual functions needs a virtual destructor.

## Move semantics

Copying a big vector copies every element. **Moving** transfers its internal buffer instead. `std::move(x)` doesn't move anything by itself — it marks `x` as "you may steal from me":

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

After a move, the source is valid but unspecified (here: empty). Don't use it again except to assign a new value.

## Templates: code for any type

A **template** lets the compiler generate a version of a function or class for each type you use it with. The whole STL is built this way.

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

Templates are checked when instantiated: `largest` works for any type that supports `<`.

```quiz id=cpp-memory-q1 type=single skill=cpp-memory
? You need a heap object owned by a single class member. Which type fits best?
+ `std::unique_ptr<T>`
- `std::shared_ptr<T>`
- `T*` with `new` in the constructor
- `std::weak_ptr<T>`
> unique_ptr expresses single ownership and frees the object automatically, at zero runtime cost.
```

```quiz id=cpp-memory-q2 type=predict skill=cpp-memory lang=cpp
? What does this print?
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
> Three owners inside the block; when `c` is destroyed, two remain.
```

```exercise
cpp-ex-top-n
```

> [!SUMMARY]
> - Prefer `std::make_unique`; use `shared_ptr` only for genuinely shared ownership.
> - `std::move` turns a copy into a cheap transfer; the moved-from object is left empty-ish.
> - Templates generate type-specific code at compile time.
