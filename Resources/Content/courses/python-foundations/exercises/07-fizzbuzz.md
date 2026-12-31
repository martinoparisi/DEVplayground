---
id: py-ex-fizzbuzz
title: FizzBuzz
kind: write
difficulty: beginner
runtime: python
lesson: py-loops
skills: py-loops, py-control
---
## Description
Read a number `n` and print the numbers from 1 to `n`, one per line, but:

- print `Fizz` instead of multiples of 3,
- `Buzz` instead of multiples of 5,
- `FizzBuzz` instead of multiples of both.

## Objective
Combine a counting loop with ordered conditions.

## Starter
```python
n = int(input())
# Loop from 1 to n (inclusive) and print the right word or number.
```

## Solution
```python
n = int(input())
for i in range(1, n + 1):
    if i % 15 == 0:
        print("FizzBuzz")
    elif i % 3 == 0:
        print("Fizz")
    elif i % 5 == 0:
        print("Buzz")
    else:
        print(i)
```

## Explanation
`range(1, n + 1)` includes `n`. The "both" case must come first; otherwise multiples of 15 would match the multiple-of-3 branch and print `Fizz`.

## Hints
1. `range(1, n + 1)` produces 1 … n — remember the stop value is excluded.
2. A multiple of both 3 and 5 is a multiple of 15.
3. Put the FizzBuzz check first in the `if`/`elif` chain.

## Tests
```test name="Up to 15"
@@stdin
15
@@expect
1
2
Fizz
4
Buzz
Fizz
7
8
Fizz
Buzz
11
Fizz
13
14
FizzBuzz
```
```test name="Up to 5" hidden
@@stdin
5
@@expect
1
2
Fizz
4
Buzz
```
