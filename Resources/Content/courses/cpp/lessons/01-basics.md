## C++ is C with a much bigger toolbox

C++ started as "C with classes" and grew into a language with a rich **standard library**. Almost every C program is still valid C++, but modern C++ code looks quite different: it uses `std::string` instead of `char*`, containers instead of raw arrays, and objects that clean up after themselves.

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

- `std::cout << value` writes to standard output; `<<` can be chained and works for every built-in type.
- `std::` is the **namespace** of the standard library. You will see `using namespace std;` in tutorials; in real code it is avoided because it pulls thousands of names into scope.
- `std::string` manages its own memory: it grows as needed and frees itself.

## Reading input

`std::cin >> x` reads one whitespace-separated value; `std::getline` reads a whole line.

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

The stream converts text to the variable's type and evaluates to `false` when reading fails — always check it.

## auto, references and range-based for

`auto` lets the compiler deduce a type from the initializer. A **reference** (`T&`) is another name for an existing variable — no copy, and changes are visible to the caller.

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

> [!TIP] Rule of thumb
> Pass small types (`int`, `double`) by value, large objects by `const&`, and use a plain `&` only when the function must modify the argument.

```quiz id=cpp-basics-q1 type=predict skill=cpp-basics lang=cpp
? What does this print?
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
> `bump` receives a copy; `bumpRef` receives a reference to `b` itself.
```

```quiz id=cpp-basics-q2 type=single skill=cpp-basics
? Which parameter type avoids copying a large vector **and** prevents the function from modifying it?
- `std::vector<int> v`
- `std::vector<int>& v`
+ `const std::vector<int>& v`
- `std::vector<int>* v`
> A const reference binds to the caller's object without copying, and the compiler rejects modifications.
```

```exercise
cpp-ex-grades
```

> [!SUMMARY]
> - Use `std::cout`/`std::cin` for I/O and `std::string` for text.
> - `auto` deduces types; references (`&`) alias existing variables.
> - Prefer `const&` for large read-only parameters and range-based `for` for iteration.
