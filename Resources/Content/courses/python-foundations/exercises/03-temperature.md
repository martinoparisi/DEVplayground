---
id: py-ex-temperature
title: Celsius to Fahrenheit
kind: write
difficulty: beginner
runtime: python
lesson: py-types
skills: py-variables, py-io
---
## Description
Read a temperature in degrees Celsius (it may have decimals) and print it in Fahrenheit **with exactly one decimal**.

The formula is `F = C × 9 / 5 + 32`.

| Input | Output |
|-------|--------|
| `0` | `32.0` |
| `36.6` | `97.9` |

Print only the number.

## Objective
Convert input to the right type and format a float.

## Starter
```python
celsius = input()
# Convert the text to a number, compute Fahrenheit, print it with one decimal.
```

## Solution
```python
celsius = float(input())
fahrenheit = celsius * 9 / 5 + 32
print(f"{fahrenheit:.1f}")
```

## Explanation
`input()` returns text, so `float()` converts it first. `:.1f` inside the f-string rounds to one decimal and always shows it, so `32` prints as `32.0`.

## Hints
1. `input()` gives you a string — arithmetic needs a number. Which conversion accepts decimals?
2. Compute `celsius * 9 / 5 + 32` after converting with `float(...)`.
3. Format with an f-string: `f"{value:.1f}"`.

## Tests
```test name="Freezing point"
@@stdin
0
@@expect
32.0
```
```test name="Body temperature"
@@stdin
36.6
@@expect
97.9
```
```test name="Where the scales meet" hidden
@@stdin
-40
@@expect
-40.0
```
