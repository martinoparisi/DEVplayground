---
id: py-ex-seconds
title: Seconds to a clock
kind: write
difficulty: beginner
runtime: python
lesson: py-operators
skills: py-operators, py-io
---
## Description
Read a whole number of seconds and print it as `H:MM:SS` — hours without padding, minutes and seconds always with two digits.

| Input | Output |
|-------|--------|
| `3725` | `1:02:05` |
| `59` | `0:00:59` |

## Objective
Use `//` and `%` to split a quantity into units.

## Starter
```python
total = int(input())
# Compute hours, minutes and seconds, then print H:MM:SS.
```

## Solution
```python
total = int(input())
hours = total // 3600
minutes = total % 3600 // 60
seconds = total % 60
print(f"{hours}:{minutes:02d}:{seconds:02d}")
```

## Explanation
`// 3600` counts whole hours; `% 3600` keeps what is left, and `// 60` turns that into minutes. `:02d` pads an integer to two digits with a leading zero.

## Hints
1. An hour has 3600 seconds and a minute 60. Which operator gives "how many whole hours"?
2. `%` gives what is left over: `total % 3600` is the part of the time below one hour.
3. Pad with zeros in an f-string: `f"{minutes:02d}"`.

## Tests
```test name="Just over an hour"
@@stdin
3725
@@expect
1:02:05
```
```test name="Under a minute"
@@stdin
59
@@expect
0:00:59
```
```test name="Almost a day" hidden
@@stdin
86399
@@expect
23:59:59
```
```test name="Zero" hidden
@@stdin
0
@@expect
0:00:00
```
