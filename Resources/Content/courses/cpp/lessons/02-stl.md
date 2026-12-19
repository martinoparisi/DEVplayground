## The Standard Template Library

The STL gives you tested, efficient data structures and algorithms. You rarely need raw arrays or hand-written sorting in C++.

| Container | Use it for | Lookup |
|-----------|-----------|--------|
| `std::vector<T>` | a growable array (the default choice) | by index, O(1) |
| `std::map<K, V>` | sorted key → value pairs | by key, O(log n) |
| `std::unordered_map<K, V>` | key → value, no order | by key, O(1) average |
| `std::set<T>` | unique sorted values | O(log n) |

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

A `std::map` keeps its keys sorted, so iterating it prints `apple` before `pear` no matter the insertion order.

## Algorithms and lambdas

`<algorithm>` works on any range through **iterators** (`begin()`/`end()`). A **lambda** is an inline function, perfect for custom comparisons:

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

The `[]` is the **capture list**: `[&limit]` would let the lambda read a local variable `limit` by reference, `[=]` captures copies.

```quiz id=cpp-stl-q1 type=predict skill=cpp-stl lang=cpp
? What does this print?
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
> Keys are visited in sorted order: a, b, n.
```

```quiz id=cpp-stl-q2 type=multiple skill=cpp-stl
? Which statements about `std::vector` are true?
+ It stores its elements contiguously in memory
+ `push_back` may reallocate and move existing elements
- Accessing `v[10]` on a 3-element vector throws an exception
+ `v.at(10)` on a 3-element vector throws `std::out_of_range`
> `operator[]` does no bounds checking (undefined behaviour); `at()` checks.
```

> [!MISTAKE] Iterator invalidation
> Adding elements to a vector while looping over it with iterators can invalidate them. Collect changes first, then apply them.

```exercise
cpp-ex-word-count
```

> [!SUMMARY]
> - `vector` is the default container; `map` keeps keys sorted.
> - `<algorithm>` functions take iterator ranges; lambdas customise them.
> - Structured bindings (`auto [k, v]`) unpack pairs neatly.
