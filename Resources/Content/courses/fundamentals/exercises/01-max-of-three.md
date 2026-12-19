---
id: fun-ex-max-of-three
title: The largest of three
kind: write
difficulty: beginner
runtime: python
lesson: fun-algorithms
skills: fun-algorithms
---
## Description
Read three integers, one per line, and print the largest. **Do not use `max()`** — write the algorithm yourself with comparisons.

## Objective
Express an algorithm precisely with comparisons.

## Starter
```python
a = int(input())
b = int(input())
c = int(input())
# Print the largest without using max().
```

## Solution
```python
a = int(input())
b = int(input())
c = int(input())
largest = a
if b > largest:
    largest = b
if c > largest:
    largest = c
print(largest)
```

## Explanation
The "largest so far" algorithm: start with the first value and replace it whenever a bigger one appears. It works for any number of values and handles ties naturally.

## Hints
1. Keep a variable for "the largest so far", starting with `a`.
2. Compare it with `b`, then with `c`, replacing it when you find something bigger.
3. Two independent `if` statements are enough — no `elif` needed.

## Tests
```test name="Last is largest"
@@stdin
3
7
9
@@expect
9
```
```test name="First is largest"
@@stdin
10
2
5
@@expect
10
```
```test name="Negatives and ties" hidden
@@stdin
-4
-4
-9
@@expect
-4
```

## Checks
- forbid `max\(` Write the comparisons yourself instead of calling max().
