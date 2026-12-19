---
id: py-ex-refactor-loop
title: Refactor to a comprehension
kind: refactor
difficulty: beginner
runtime: python
lesson: py-comprehensions
skills: py-comprehensions
---
## Description
`even_squares` works, but it is longer than it needs to be. Rewrite its body as a **single list comprehension** that returns the squares of the even numbers, without `append`.

The behaviour must not change — the tests already pass with the current code; the code checks verify the refactoring.

## Objective
Replace the build-a-list loop pattern with a comprehension.

## Starter
```python
def even_squares(numbers):
    result = []
    for n in numbers:
        if n % 2 == 0:
            result.append(n * n)
    return result
```

## Solution
```python
def even_squares(numbers):
    return [n * n for n in numbers if n % 2 == 0]
```

## Explanation
The loop has exactly the shape a comprehension expresses: an expression (`n * n`), an iteration (`for n in numbers`) and a filter (`if n % 2 == 0`).

## Hints
1. Identify the three parts of the loop: what is added, what is iterated, what is filtered.
2. The general form is `[expression for item in iterable if condition]`.
3. `return [n * n for n in numbers if n % 2 == 0]`.

## Tests
```test name="Mixed numbers"
@@append
print(even_squares([1, 2, 3, 4]))
@@expect
[4, 16]
```
```test name="Empty"
@@append
print(even_squares([]))
@@expect
[]
```
```test name="Negatives" hidden
@@append
print(even_squares([-2, 5, 6]))
@@expect
[4, 36]
```

## Checks
- forbid `\.append\(` Build the list with a comprehension instead of `append`.
- require `\[.+\bfor\b.+\bin\b.+\]` Use a list comprehension.
