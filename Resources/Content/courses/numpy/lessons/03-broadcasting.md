## Think in whole arrays

Arithmetic between arrays works element by element, and so do functions like `np.sqrt`, `np.exp` or `np.round`. Writing `prices * quantities` instead of a loop is called **vectorization**: shorter, clearer and much faster.

```python runtime=python-data
import numpy as np

prices = np.array([9.9, 24.0, 3.2])
quantities = np.array([2, 1, 10])
line_totals = prices * quantities
print(line_totals, line_totals.sum(), np.round(line_totals * 1.22, 2))
print(np.sqrt([4, 9, 16]), np.maximum([1, 5, 3], 2))
```

## Broadcasting

Arrays of different shapes can still be combined when their shapes are **compatible**: comparing from the last dimension, sizes must be equal or 1. A size-1 (or missing) dimension is stretched to match.

| Shapes | Result |
|--------|--------|
| `(3,)` and scalar | `(3,)` |
| `(4, 3)` and `(3,)` | `(4, 3)` — the row is repeated for every row |
| `(4, 3)` and `(4, 1)` | `(4, 3)` — the column is repeated for every column |
| `(4, 3)` and `(4,)` | error: 3 vs 4 |

```python runtime=python-data
import numpy as np

# rows = students, columns = exams
scores = np.array([[70, 80, 90],
                   [60, 65, 70],
                   [85, 95, 100]], dtype=float)

exam_means = scores.mean(axis=0)              # one mean per column (exam)
centered = scores - exam_means                # (3,3) - (3,) broadcasts across rows
student_max = scores.max(axis=1, keepdims=True)   # (3,1) column vector
relative = scores / student_max               # each row divided by its own maximum
print(exam_means)
print(centered)
print(np.round(relative, 2))
```

## Axes

Aggregations (`sum`, `mean`, `min`, `max`, `std`, `argmax`) take an `axis`: `axis=0` collapses the rows (one result per column), `axis=1` collapses the columns (one result per row). `keepdims=True` keeps the collapsed dimension with size 1, which is exactly what you need to broadcast the result back.

## A classic: normalisation

Scaling each feature (column) to mean 0 and standard deviation 1 is a standard step before machine learning:

```python runtime=python-data
import numpy as np

data = np.array([[180, 75], [165, 60], [172, 68], [190, 90]], dtype=float)  # height, weight
z = (data - data.mean(axis=0)) / data.std(axis=0)
print(np.round(z, 2))
print(np.round(z.mean(axis=0), 6), np.round(z.std(axis=0), 6))
```

```quiz id=np-bc-q1 type=single skill=np-broadcasting
? Which shape pair broadcasts?
+ `(5, 3)` and `(1, 3)`
- `(5, 3)` and `(5,)`
- `(2, 4)` and `(4, 2)`
- `(3,)` and `(4,)`
> Compared from the right: 3 vs 3 and 5 vs 1 are compatible.
```

```quiz id=np-bc-q2 type=single skill=np-broadcasting
? `m` has shape (100, 4). What shape does `m.mean(axis=0)` have?
+ `(4,)`
- `(100,)`
- `(100, 4)`
- `()`
> axis=0 collapses the 100 rows, leaving one mean per column.
```

```exercise
np-ex-normalize
```

> [!SUMMARY]
> - Operations and ufuncs apply element-wise: vectorize instead of looping.
> - Broadcasting stretches size-1 dimensions; shapes are compared from the right.
> - `axis=0` aggregates per column, `axis=1` per row; `keepdims=True` helps broadcast back.
