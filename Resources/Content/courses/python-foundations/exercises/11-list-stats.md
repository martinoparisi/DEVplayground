---
id: py-ex-list-stats
title: Quick statistics
kind: write
difficulty: beginner
runtime: python
lesson: py-lists
skills: py-collections, py-loops
---
## Description
Read one line of integers separated by spaces. Print three lines:

1. the numbers sorted in ascending order, separated by spaces;
2. the largest and the smallest number, separated by a space;
3. how many numbers are **strictly greater** than the average.

For `5 3 9 1` the average is 4.5, so:

```text
1 3 5 9
9 1
2
```

## Objective
Convert input into a list and use list operations and built-ins.

## Starter
```python
line = input()
# Turn the line into a list of ints, then print the three results.
```

## Solution
```python
numbers = [int(x) for x in input().split()]
ordered = sorted(numbers)
print(" ".join(str(n) for n in ordered))
print(max(numbers), min(numbers))
average = sum(numbers) / len(numbers)
above = 0
for n in numbers:
    if n > average:
        above += 1
print(above)
```

## Explanation
`split()` produces strings, so each must be converted with `int`. `sorted` returns a new list; `join` needs strings, hence `str(n)`. Counting with an accumulator answers the last question.

## Hints
1. `input().split()` gives a list of strings; convert each with `int()` (a loop with `append` works).
2. `sorted(numbers)`, `max(numbers)` and `min(numbers)` do most of the work. To print a list without brackets, join strings: `" ".join(...)`.
3. Compute the average once with `sum(numbers) / len(numbers)`, then count numbers greater than it.

## Tests
```test name="Four numbers"
@@stdin
5 3 9 1
@@expect
1 3 5 9
9 1
2
```
```test name="Single number"
@@stdin
7
@@expect
7
7 7
0
```
```test name="Duplicates" hidden
@@stdin
2 2 2 8
@@expect
2 2 2 8
8 2
1
```
