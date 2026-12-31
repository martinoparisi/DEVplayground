---
id: np-ex-stats
title: Array statistics
kind: write
difficulty: beginner
runtime: python-data
lesson: np-arrays
skills: np-arrays
---
## Description
Write `describe(values)` that converts a list of numbers to a NumPy array and returns a dictionary with `count`, `mean`, `std` (population standard deviation), `min`, `max` and `range` — all as Python floats rounded to 2 decimals except `count` (an int). Do it without Python loops.

## Objective
Create arrays and use NumPy's aggregate methods.

## Starter
```python
import numpy as np

def describe(values):
    total = 0
    for v in values:
        total += v
    return {"count": len(values), "mean": total / len(values)}
```

## Solution
```python
import numpy as np

def describe(values):
    a = np.asarray(values, dtype=float)
    return {
        "count": int(a.size),
        "mean": round(float(a.mean()), 2),
        "std": round(float(a.std()), 2),
        "min": round(float(a.min()), 2),
        "max": round(float(a.max()), 2),
        "range": round(float(a.max() - a.min()), 2),
    }
```

## Explanation
`np.asarray(..., dtype=float)` builds the array once; every statistic is then a single vectorized call. Converting with `float()`/`int()` returns plain Python numbers, which print cleanly.

## Hints
1. `a = np.asarray(values, dtype=float)`.
2. Use `a.mean()`, `a.std()`, `a.min()`, `a.max()`.
3. Wrap results in `round(float(...), 2)`.

## Tests
```test name="Describe"
@@append
print(describe([2, 4, 4, 4, 5, 5, 7, 9]))
@@expect
{'count': 8, 'mean': 5.0, 'std': 2.0, 'min': 2.0, 'max': 9.0, 'range': 7.0}
```
```test name="Decimals" hidden
@@append
print(describe([1.5, 2.25, 10]))
@@expect
{'count': 3, 'mean': 4.58, 'std': 3.84, 'min': 1.5, 'max': 10.0, 'range': 8.5}
```
