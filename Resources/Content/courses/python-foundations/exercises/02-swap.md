---
id: py-ex-swap
title: Swap two values
kind: fix
difficulty: beginner
runtime: python
lesson: py-variables
skills: py-variables
---
## Description
The program reads two lines and should print them in **reverse order**. It currently prints the second line twice. Find the bug and fix it.

## Objective
Understand that assignment rebinds a name and that the old value is lost.

## Starter
```python
left = input()
right = input()

# Swap the two values.
left = right
right = left

print(left)
print(right)
```

## Solution
```python
left = input()
right = input()

left, right = right, left

print(left)
print(right)
```

## Explanation
After `left = right`, both names refer to the second value, so the first value is gone before `right = left` runs. Tuple assignment evaluates the whole right side first, then rebinds both names at once.

## Hints
1. Trace the program with the input `first` / `second`: what does `left` refer to after the first assignment?
2. You need to keep the original value of `left` somewhere before overwriting it — or swap both at the same time.
3. Python can assign two names at once: `a, b = b, a`.

## Tests
```test name="Two words"
@@stdin
first
second
@@expect
second
first
```
```test name="Numbers as text"
@@stdin
1
2
@@expect
2
1
```
