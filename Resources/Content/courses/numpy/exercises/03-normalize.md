---
id: np-ex-normalize
title: Min–max scaling with broadcasting
kind: write
difficulty: intermediate
runtime: python-data
lesson: np-broadcasting
skills: np-broadcasting
---
## Description
Write `minmax(data)` that scales **each column** of a 2-D array to the range 0–1: `(x - column_min) / (column_max - column_min)`. A constant column (max == min) becomes all zeros instead of dividing by zero. Return the result rounded to 3 decimals. No Python loops.

## Objective
Aggregate along an axis and broadcast the result back.

## Starter
```python
import numpy as np

def minmax(data):
    return data / data.max()
```

## Solution
```python
import numpy as np

def minmax(data):
    data = np.asarray(data, dtype=float)
    low = data.min(axis=0)
    span = data.max(axis=0) - low
    safe = np.where(span == 0, 1, span)
    return np.round((data - low) / safe, 3)
```

## Explanation
`min(axis=0)` and `max(axis=0)` have shape `(columns,)`, which broadcasts against `(rows, columns)`. Replacing zero spans with 1 avoids division by zero; since `data - low` is 0 in a constant column, the result there is 0.

## Hints
1. Column minimums: `data.min(axis=0)`.
2. `(data - low) / span` broadcasts across rows.
3. Use `np.where(span == 0, 1, span)` to protect constant columns.

## Tests
```test name="Columns scaled independently"
@@append
print(minmax([[1, 10, 5], [3, 20, 5], [2, 40, 5]]).tolist())
@@expect
[[0.0, 0.0, 0.0], [1.0, 0.333, 0.0], [0.5, 1.0, 0.0]]
```
