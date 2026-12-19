---
id: cpp-ex-word-count
title: Word frequencies
kind: write
difficulty: intermediate
runtime: cpp
lesson: cpp-stl
skills: cpp-stl
---
## Description
Read all words from standard input (separated by any whitespace), lower-case them, and print each distinct word with its count. Sort by count (highest first); words with the same count appear in alphabetical order.

Input `the cat and The dog` prints:

```text
the 2
and 1
cat 1
dog 1
```

## Objective
Count with `std::map`, then copy into a `std::vector` and sort it with a lambda.

## Starter
```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>

int main() {
    std::map<std::string, int> counts;
    std::string word;
    while (std::cin >> word) {
        counts[word]++;
    }
    for (const auto& [w, n] : counts) std::cout << w << ' ' << n << '\n';
}
```

## Solution
```cpp
#include <algorithm>
#include <cctype>
#include <iostream>
#include <map>
#include <string>
#include <vector>

int main() {
    std::map<std::string, int> counts;
    std::string word;
    while (std::cin >> word) {
        std::transform(word.begin(), word.end(), word.begin(),
                       [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
        counts[word]++;
    }
    std::vector<std::pair<std::string, int>> sorted(counts.begin(), counts.end());
    std::stable_sort(sorted.begin(), sorted.end(),
                     [](const auto& a, const auto& b) { return a.second > b.second; });
    for (const auto& [w, n] : sorted) std::cout << w << ' ' << n << '\n';
}
```

## Explanation
The map already holds the words in alphabetical order. `std::stable_sort` reorders by count while keeping equal elements in their existing (alphabetical) order, which gives the required tie-breaking for free.

## Hints
1. Lower-case each word with `std::transform` and `std::tolower` before counting.
2. Copy the map into `std::vector<std::pair<std::string, int>>`.
3. Sort by `.second` descending; `std::stable_sort` keeps alphabetical order for ties.

## Tests
```test name="Mixed case"
@@stdin
the cat and The dog
@@expect
the 2
and 1
cat 1
dog 1
```
```test name="Several lines"
@@stdin
b a b
c a b
@@expect
b 3
a 2
c 1
```
```test name="Ties are alphabetical" hidden
@@stdin
zeta alpha Mid
@@expect
alpha 1
mid 1
zeta 1
```
