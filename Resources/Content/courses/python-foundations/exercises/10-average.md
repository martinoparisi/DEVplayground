---
id: py-ex-average
title: Fix the average
kind: fix
difficulty: beginner
runtime: python
lesson: py-functions
skills: py-functions
---
## Description
`average(values)` should return the arithmetic mean of a list of numbers **as a float**, and `None` for an empty list. It has two bugs: the result is wrong for `[1, 2]`, and it crashes on `[]`.

## Objective
Debug a function using its test results.

## Starter
```python
def average(values):
    total = 0
    for v in values:
        total += v
    return total // len(values)
```

## Solution
```python
def average(values):
    if not values:
        return None
    total = 0
    for v in values:
        total += v
    return total / len(values)
```

## Explanation
`//` is floor division and throws away the fraction; `/` always returns a float. Dividing by `len([])` raises `ZeroDivisionError`, so an empty list must be handled before dividing.

## Hints
1. Run the tests and read which ones fail and how. One is a wrong value, one is a crash.
2. Which operator does floor division, and which does true division?
3. Guard the empty case at the top: `if not values: return None`.

## Tests
```test name="Fractional mean"
@@append
print(average([1, 2]))
@@expect
1.5
```
```test name="Single value"
@@append
print(average([10]))
@@expect
10.0
```
```test name="Empty list"
@@append
print(average([]))
@@expect
None
```
```test name="Three values" hidden
@@append
print(average([2, 4, 9]))
@@expect
5.0
```
