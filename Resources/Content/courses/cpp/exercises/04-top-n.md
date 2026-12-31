---
id: cpp-ex-top-n
title: Top N for any type
kind: write
difficulty: intermediate
runtime: cpp
lesson: cpp-memory
skills: cpp-memory, cpp-stl
---
## Description
Write a function template `topN` that returns the `n` largest values of a vector, largest first. If `n` is larger than the vector, return all values sorted descending. The input vector is taken **by value**, so you may sort it.

```cpp
topN(std::vector<int>{4, 9, 1, 7}, 2)   // {9, 7}
```

The tests add a `main` that uses `topN` with `int`, `double` and `std::string`.

## Objective
Write a generic function that works for any type with `<`.

## Starter
```cpp
#include <algorithm>
#include <vector>

std::vector<int> topN(std::vector<int> values, std::size_t n) {
    return values;
}
```

## Solution
```cpp
#include <algorithm>
#include <functional>
#include <vector>

template <typename T>
std::vector<T> topN(std::vector<T> values, std::size_t n) {
    std::sort(values.begin(), values.end(), std::greater<T>());
    if (values.size() > n) values.resize(n);
    return values;
}
```

## Explanation
`std::greater<T>()` sorts in descending order for any `T` that supports `>`; `resize(n)` drops the rest. Because `values` is a copy, the caller's vector is untouched.

## Hints
1. Start with `template <typename T>` and replace `int` with `T`.
2. Sort descending with `std::sort(..., std::greater<T>())` (from `<functional>`).
3. Shrink with `values.resize(n)` only when the vector is longer than `n`.

## Tests
```test name="Integers"
@@append
#include <iostream>
int main() {
    for (int v : topN(std::vector<int>{4, 9, 1, 7}, 2)) std::cout << v << ' ';
    std::cout << '\n';
}
@@expect
9 7
```
```test name="Strings and doubles"
@@append
#include <iostream>
#include <string>
int main() {
    for (const auto& s : topN(std::vector<std::string>{"pear", "apple", "fig"}, 5)) std::cout << s << ' ';
    for (double d : topN(std::vector<double>{0.5, 2.5}, 1)) std::cout << d;
    std::cout << '\n';
}
@@expect
pear fig apple 2.5
```
