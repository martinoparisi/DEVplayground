---
id: fun-ex-countdown
title: Fix the countdown
kind: fix
difficulty: beginner
runtime: python
lesson: fun-flow
skills: fun-flow
---
## Description
The program should read a number `n` and print `n, n-1, …, 1`, one per line, followed by `Liftoff!`. As written it never ends (the tests stop it at the time limit). Find out why and fix it.

## Objective
Make sure a loop makes progress toward its termination condition.

## Starter
```python
n = int(input())
while n > 0:
    print(n)
print("Liftoff!")
```

## Solution
```python
n = int(input())
while n > 0:
    print(n)
    n = n - 1
print("Liftoff!")
```

## Explanation
The condition `n > 0` only becomes false if `n` changes inside the loop. Decrementing `n` each iteration provides the progress the loop needs.

## Hints
1. Trace the loop: does `n` ever change?
2. Each iteration must bring `n` closer to 0.
3. Add `n = n - 1` inside the loop body, after the print.

## Tests
```test name="From 3"
@@stdin
3
@@expect
3
2
1
Liftoff!
```
```test name="From 1"
@@stdin
1
@@expect
1
Liftoff!
```
