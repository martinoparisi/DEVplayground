---
id: py-ex-leap-year
title: Leap year
kind: write
difficulty: beginner
runtime: python
lesson: py-conditionals
skills: py-control, py-operators
---
## Description
Read a year and print `leap` if it is a leap year, otherwise `common`.

The Gregorian rule: a year is a leap year if it is divisible by 4 — **except** years divisible by 100, which are leap years only if they are also divisible by 400.

| Year | Result |
|------|--------|
| 2024 | leap |
| 1900 | common |
| 2000 | leap |

## Objective
Translate a rule with exceptions into correctly ordered conditions.

## Starter
```python
year = int(input())
# Print "leap" or "common".
```

## Solution
```python
year = int(input())
if year % 400 == 0:
    print("leap")
elif year % 100 == 0:
    print("common")
elif year % 4 == 0:
    print("leap")
else:
    print("common")
```

## Explanation
Checking the most specific rule first (divisible by 400) makes each later branch simple. An equivalent one-liner is `year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)`.

## Hints
1. "Divisible by n" means `year % n == 0`.
2. Test the most specific case first: 400, then 100, then 4.
3. In an `if`/`elif` chain only the first true branch runs — so 1900 must hit the "divisible by 100" branch before the "divisible by 4" one.

## Tests
```test name="2024"
@@stdin
2024
@@expect
leap
```
```test name="1900"
@@stdin
1900
@@expect
common
```
```test name="2000"
@@stdin
2000
@@expect
leap
```
```test name="2023" hidden
@@stdin
2023
@@expect
common
```
```test name="2100" hidden
@@stdin
2100
@@expect
common
```
