---
id: py-ex-digit-sum
title: Sum of digits
kind: complete
difficulty: beginner
runtime: python
lesson: py-loops
skills: py-loops, py-operators
---
## Description
Complete the program so it prints the sum of the digits of a non-negative integer — for `1234` that is `1 + 2 + 3 + 4 = 10`.

Fill in the two lines marked `TODO`. Use arithmetic: the last digit of `n` is `n % 10`, and `n // 10` removes it.

## Objective
Use a `while` loop whose condition is changed by the loop body.

## Starter
```python
n = int(input())
total = 0
while n > 0:
    last_digit = 0   # TODO: the last digit of n
    total += last_digit
    n = 0            # TODO: n without its last digit
print(total)
```

## Solution
```python
n = int(input())
total = 0
while n > 0:
    last_digit = n % 10
    total += last_digit
    n = n // 10
print(total)
```

## Explanation
Each iteration peels off one digit: `% 10` reads it, `// 10` drops it. When `n` reaches 0 there are no digits left and the loop ends.

## Hints
1. What is `1234 % 10`? What is `1234 // 10`?
2. Replace the first `0` with an expression using `%`, the second with one using `//`.
3. `last_digit = n % 10` and `n = n // 10`.

## Tests
```test name="1234"
@@stdin
1234
@@expect
10
```
```test name="Single digit"
@@stdin
9
@@expect
9
```
```test name="Zeros inside" hidden
@@stdin
1000000
@@expect
1
```
```test name="Large" hidden
@@stdin
987654321
@@expect
45
```

## Checks
- forbid `str\(` Solve it with arithmetic (`%` and `//`), not by converting to a string.
