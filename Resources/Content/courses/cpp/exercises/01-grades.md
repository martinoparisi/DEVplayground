---
id: cpp-ex-grades
title: Grade report
kind: write
difficulty: beginner
runtime: cpp
lesson: cpp-basics
skills: cpp-basics
---
## Description
Read lines of `name score` pairs until the input ends. Print how many students there are, the average score with one decimal, and the best student:

```text
students 3
average 82.7
best Linus 91
```

If two students share the best score, keep the first one. If there is no input at all, print `no students`.

## Objective
Read with `std::cin` in a loop, keep running totals, and format output with `std::fixed` and `std::setprecision`.

## Starter
```cpp
#include <iostream>
#include <string>

int main() {
    std::string name;
    int score;
    // while (std::cin >> name >> score) { ... }
    std::cout << "no students\n";
}
```

## Solution
```cpp
#include <iomanip>
#include <iostream>
#include <string>

int main() {
    std::string name, bestName;
    int score = 0, bestScore = 0, count = 0;
    long total = 0;
    while (std::cin >> name >> score) {
        if (count == 0 || score > bestScore) {
            bestScore = score;
            bestName = name;
        }
        total += score;
        ++count;
    }
    if (count == 0) {
        std::cout << "no students\n";
        return 0;
    }
    std::cout << "students " << count << '\n';
    std::cout << std::fixed << std::setprecision(1) << "average " << static_cast<double>(total) / count << '\n';
    std::cout << "best " << bestName << ' ' << bestScore << '\n';
}
```

## Explanation
`std::cin >> name >> score` returns the stream, which converts to `false` at the end of input, so the `while` stops by itself. `static_cast<double>` avoids integer division, and `std::fixed << std::setprecision(1)` prints exactly one decimal.

## Hints
1. Loop with `while (std::cin >> name >> score)`.
2. Track `count`, `total`, `bestName` and `bestScore`; update the best only when the score is strictly greater.
3. `#include <iomanip>` and print with `std::fixed << std::setprecision(1)`.

## Tests
```test name="Three students"
@@stdin
Ada 72
Linus 91
Grace 85
@@expect
students 3
average 82.7
best Linus 91
```
```test name="Tie keeps the first"
@@stdin
Ada 90
Alan 90
@@expect
students 2
average 90.0
best Ada 90
```
```test name="No input" hidden
@@stdin
@@expect
no students
```
