## Big problems are many small problems

"Build a budgeting app" is too big to code directly. **Decomposition** breaks it into smaller problems until each one is easy: read transactions, categorise them, total each category, display a report. Each piece can then be written, tested and understood on its own.

> [!DEFINITION] Decomposition
> Splitting a problem into sub-problems, each with a clear input and output, until every sub-problem is simple to solve.

## Functions are the unit of decomposition

In code, each sub-problem usually becomes a **function**: it receives inputs as parameters and returns an output. Here is "report the average grade and whether the student passed" decomposed into three functions:

```python
def average(grades):
    return sum(grades) / len(grades)

def passed(avg, threshold=6):
    return avg >= threshold

def report(name, grades):
    avg = average(grades)
    status = "passed" if passed(avg) else "failed"
    return f"{name}: {avg:.1f} ({status})"

print(report("Ada", [7, 8, 6]))
print(report("Bob", [5, 6, 4]))
```

Each function does one job and is easy to check on its own: `average([7, 8, 6])` should be 7.0 — you can verify that before writing `report`.

## Top-down design

A useful strategy: write the top-level steps first, as calls to functions that don't exist yet, then implement each one.

```text
main:
    transactions = read_transactions()
    totals = totals_by_category(transactions)
    print_report(totals)
```

This keeps you focused on *what* happens before *how*. Each line becomes a smaller problem to solve.

```quiz id=fun-dec-q1 type=single skill=fun-decomposition
? Which function design is easiest to test?
- A function that reads input, computes, and prints the result
+ A function that takes values as parameters and returns a result
- A function that changes several global variables
> Parameters in, return value out: you can call it with known inputs and compare the output, without typing input or reading the screen.
```

## Test small, then combine

Bugs are cheapest when caught in a small piece. After writing a function, try it with a few inputs, including edge cases (empty list, zero, negative numbers):

```python
def initials(full_name):
    return "".join(part[0].upper() for part in full_name.split())

print(initials("ada lovelace"))
print(initials("Grace Brewster Hopper"))
print(initials(""))
```

The empty string returns an empty result instead of crashing — good to know *before* building on it.

```quiz id=fun-dec-q2 type=multiple skill=fun-decomposition
? Good signs that a function should be split? Select all that apply.
+ Its name needs "and" to describe what it does
+ It is hard to test without typing input by hand
- It has a docstring
+ It is very long with several unrelated sections
> One job per function. Names with "and", long bodies and untestable mixtures of I/O and logic are signals to decompose.
```

```quiz id=fun-dec-q3 type=predict skill=fun-decomposition
? What does this print?
~~~
def double(x):
    return x * 2

def add_one(x):
    return x + 1

print(add_one(double(5)), double(add_one(5)))
~~~
= 11 12
> Composition order matters: add_one(10) = 11, double(6) = 12.
```

> [!SUMMARY]
> - Decompose problems until each piece is simple.
> - Functions with parameters and return values are testable building blocks.
> - Design top-down; test bottom-up, edge cases included.
