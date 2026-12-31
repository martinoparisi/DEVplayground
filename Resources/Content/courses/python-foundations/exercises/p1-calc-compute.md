---
id: py-proj-calc-1
title: "Calculator 1/3: compute one expression"
kind: project
difficulty: beginner
runtime: python
project: py-proj-calculator
skills: py-functions, py-operators
---
## Description
Read one line containing an expression of the form `left operator right`, separated by spaces — for example `3 + 4` or `10 / 4`. Support `+`, `-`, `*` and `/`, and print the result:

- if the result is a whole number, print it **without** decimals (`7`, not `7.0`);
- otherwise print it rounded to 2 decimals (`0.33`).

Structure the code with two functions — `calculate(left, operator, right)` and `format_number(value)` — so the next milestones can build on them.

## Objective
Parse input and separate computation from formatting.

## Starter
```python
def calculate(left, operator, right):
    # Return the result of applying operator to two floats.
    pass


def format_number(value):
    # Return "7" for 7.0 and "0.33" for 0.3333...
    pass


line = input()
# Split the line, convert the numbers, calculate and print.
```

## Solution
```python
def calculate(left, operator, right):
    if operator == "+":
        return left + right
    if operator == "-":
        return left - right
    if operator == "*":
        return left * right
    if operator == "/":
        return left / right


def format_number(value):
    if value == int(value):
        return str(int(value))
    return str(round(value, 2))


line = input()
left, operator, right = line.split()
result = calculate(float(left), operator, float(right))
print(format_number(result))
```

## Explanation
Converting both operands with `float` lets decimals work. `value == int(value)` detects whole numbers, which are printed through `int` to drop the `.0`.

## Hints
1. `line.split()` turns `"3 + 4"` into `["3", "+", "4"]`; unpack it into three names.
2. In `calculate`, compare `operator` with each symbol and return the matching arithmetic.
3. A float is whole when `value == int(value)`; then print `str(int(value))`, else `str(round(value, 2))`.

## Tests
```test name="Addition"
@@stdin
3 + 4
@@expect
7
```
```test name="Division with decimals"
@@stdin
10 / 4
@@expect
2.5
```
```test name="Decimal operand"
@@stdin
2 * 3.5
@@expect
7
```
```test name="Negative result" hidden
@@stdin
7 - 10
@@expect
-3
```
```test name="Rounding" hidden
@@stdin
1 / 3
@@expect
0.33
```
