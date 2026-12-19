---
id: py-ex-safe-sum
title: Sum what you can
kind: debug
difficulty: intermediate
runtime: python
lesson: py-errors
skills: py-errors
---
## Description
The program reads comma-separated values and prints the sum of the **whole numbers** among them, plus how many values were skipped. It crashes on inputs such as `4, x, 10, 2.5, -3`.

Run it, read the traceback, and make it robust: invalid values (like `x` or `2.5`) must be skipped and counted, not crash the program.

```text
sum 11
skipped 2
```

## Objective
Use the traceback to locate a failure, then handle the specific exception.

## Starter
```python
raw = input()
total = 0
skipped = 0
for part in raw.split(","):
    total += int(part)
print("sum", total)
print("skipped", skipped)
```

## Solution
```python
raw = input()
total = 0
skipped = 0
for part in raw.split(","):
    try:
        total += int(part)
    except ValueError:
        skipped += 1
print("sum", total)
print("skipped", skipped)
```

## Explanation
The traceback ends with `ValueError: invalid literal for int() with base 10: ' x'`, pointing at the `int(part)` line. Wrapping just that conversion in `try`/`except ValueError` skips bad values while the loop continues. `int()` already ignores surrounding spaces.

## Hints
1. Run it with the failing input and read the **last** line of the traceback. Which line and which exception?
2. Wrap only the risky conversion in `try:` and catch that specific exception type.
3. In the `except ValueError:` block, add 1 to `skipped`.

## Tests
```test name="Mixed values"
@@stdin
4, x, 10, 2.5, -3
@@expect
sum 11
skipped 2
```
```test name="All valid"
@@stdin
1,2,3
@@expect
sum 6
skipped 0
```
```test name="Nothing valid" hidden
@@stdin
abc
@@expect
sum 0
skipped 1
```

## Checks
- require `except\s+ValueError` Catch the specific `ValueError`, not every exception.
