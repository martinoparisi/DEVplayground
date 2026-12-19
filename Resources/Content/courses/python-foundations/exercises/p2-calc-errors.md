---
id: py-proj-calc-2
title: "Calculator 2/3: handle bad input"
kind: project
difficulty: beginner
runtime: python
project: py-proj-calculator
skills: py-errors, py-functions
---
## Description
Your calculator crashes on bad input. Make it print a clear message instead, exactly as follows:

| Input | Output |
|-------|--------|
| `5 / 0` | `Error: division by zero` |
| `2 ^ 3` | `Error: unknown operator ^` |
| `two + 3` | `Error: invalid number` |
| `3 +` | `Error: expected: number operator number` |

Valid expressions still print their result as in milestone 1. Your code from milestone 1 is already in the editor.

## Objective
Anticipate every failure and handle it with specific exceptions.

## Starter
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
        if right == 0:
            raise ZeroDivisionError("division by zero")
        return left / right
    raise ValueError(f"unknown operator {operator}")


def format_number(value):
    if value == int(value):
        return str(int(value))
    return str(round(value, 2))


def evaluate(line):
    parts = line.split()
    if len(parts) != 3:
        return "Error: expected: number operator number"
    left, operator, right = parts
    try:
        a, b = float(left), float(right)
    except ValueError:
        return "Error: invalid number"
    try:
        return format_number(calculate(a, operator, b))
    except ZeroDivisionError:
        return "Error: division by zero"
    except ValueError as error:
        return f"Error: {error}"


print(evaluate(input()))
```

## Explanation
Each failure has its own check: wrong number of parts, numbers that don't parse, unknown operators (raised by `calculate`) and division by zero. Moving the logic into `evaluate(line)` returning a string prepares the loop in milestone 3.

## Hints
1. Check `len(line.split())` before unpacking — unpacking the wrong number of parts raises `ValueError` too, but with a different meaning.
2. Convert the numbers inside `try`/`except ValueError`; make `calculate` raise for unknown operators.
3. Put everything in a function `evaluate(line)` that returns either the formatted result or the error message.

## Tests
```test name="Still computes"
@@stdin
6 * 7
@@expect
42
```
```test name="Division by zero"
@@stdin
5 / 0
@@expect
Error: division by zero
```
```test name="Unknown operator"
@@stdin
2 ^ 3
@@expect
Error: unknown operator ^
```
```test name="Invalid number"
@@stdin
two + 3
@@expect
Error: invalid number
```
```test name="Missing operand"
@@stdin
3 +
@@expect
Error: expected: number operator number
```
