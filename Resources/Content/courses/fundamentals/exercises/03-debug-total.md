---
id: fun-ex-debug-total
title: The total is wrong
kind: debug
difficulty: beginner
runtime: python
lesson: fun-debugging
skills: fun-debugging, fun-state
---
## Description
The program reads prices (one per line, ending with a line `end`) and should print the total with two decimals. It runs without errors but the result is wrong. Use print-tracing or a trace table to find the logic error, then fix it.

For `2.50`, `3.00`, `end` the output must be `5.50`.

## Objective
Find a silent logic error by observing state.

## Starter
```python
total = 0
while True:
    line = input()
    if line == "end":
        break
    price = float(line)
    total = price
print(f"{total:.2f}")
```

## Solution
```python
total = 0
while True:
    line = input()
    if line == "end":
        break
    price = float(line)
    total = total + price
print(f"{total:.2f}")
```

## Explanation
`total = price` replaces the running total with the latest price instead of adding to it, so only the last price survives. The accumulator must combine the old value with the new one.

## Hints
1. Add `print("debug", price, total)` inside the loop and run it. What happens to `total` each time?
2. An accumulator must use its *previous* value when updating.
3. Change `total = price` to `total = total + price` (or `total += price`).

## Tests
```test name="Two prices"
@@stdin
2.50
3.00
end
@@expect
5.50
```
```test name="Several prices"
@@stdin
1.10
2.20
3.30
end
@@expect
6.60
```
```test name="No prices" hidden
@@stdin
end
@@expect
0.00
```
