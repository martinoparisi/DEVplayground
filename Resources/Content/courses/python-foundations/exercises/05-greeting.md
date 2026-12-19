---
id: py-ex-greeting
title: Personal greeting
kind: write
difficulty: beginner
runtime: python
lesson: py-io
skills: py-io
---
## Description
Read a name on the first line and a year of birth on the second. Print a greeting that says how old the person turns in 2026:

```text
Hello, Ada! In 2026 you turn 36.
```

Do not print prompts — read with plain `input()`.

## Objective
Combine input, conversion and f-string output.

## Starter
```python
# Read the name and the year, then print the greeting.
```

## Solution
```python
name = input()
year = int(input())
print(f"Hello, {name}! In 2026 you turn {2026 - year}.")
```

## Explanation
The year must be converted with `int()` before subtracting. An f-string puts both values into the sentence with the exact punctuation required.

## Hints
1. Call `input()` twice: once for the name, once for the year.
2. The year is text until you convert it with `int(...)`.
3. `f"Hello, {name}! In 2026 you turn {2026 - year}."` — check every space and punctuation mark.

## Tests
```test name="Ada"
@@stdin
Ada
1990
@@expect
Hello, Ada! In 2026 you turn 36.
```
```test name="Linus"
@@stdin
Linus
2007
@@expect
Hello, Linus! In 2026 you turn 19.
```
