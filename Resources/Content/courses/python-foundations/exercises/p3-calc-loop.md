---
id: py-proj-calc-3
title: "Calculator 3/3: keep going until quit"
kind: project
difficulty: intermediate
runtime: python
project: py-proj-calculator
skills: py-loops, py-functions
---
## Description
Turn the calculator into an interactive tool. Read lines one at a time and print a result (or error message) for each. When the line is `quit`, stop and print a summary with the number of **successful** calculations:

```text
1 + 1
2 * 3
5 / 0
quit
```
→
```text
2
6
Error: division by zero
Bye. 2 calculations.
```

Use singular for one: `Bye. 1 calculation.`

## Objective
Write a main loop around well-tested functions.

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


def main():
    successes = 0
    while True:
        line = input().strip()
        if line == "quit":
            break
        result = evaluate(line)
        if not result.startswith("Error"):
            successes += 1
        print(result)
    noun = "calculation" if successes == 1 else "calculations"
    print(f"Bye. {successes} {noun}.")


main()
```

## Explanation
`while True` with `break` on `quit` handles an unknown number of lines. Because `evaluate` returns a string, the loop only has to decide whether it was a success. Keeping the loop in `main()` makes the top level of the file one line.

## Hints
1. Wrap the read–evaluate–print step in `while True:` and `break` when the line is `quit`.
2. Count successes: a result is successful when it does not start with `"Error"`.
3. Choose the word with `"calculation" if successes == 1 else "calculations"`.

## Tests
```test name="Session"
@@stdin
1 + 1
2 * 3
5 / 0
quit
@@expect
2
6
Error: division by zero
Bye. 2 calculations.
```
```test name="Single calculation"
@@stdin
9 / 3
quit
@@expect
3
Bye. 1 calculation.
```
```test name="Immediate quit" hidden
@@stdin
quit
@@expect
Bye. 0 calculations.
```
