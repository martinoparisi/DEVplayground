## Slicing in several dimensions

Each dimension gets its own `start:stop:step` slice, separated by commas: `m[rows, cols]`.

```python runtime=python-data
import numpy as np

m = np.arange(1, 21).reshape(4, 5)
print(m)
print(m[0])          # first row
print(m[:, 0])       # first column
print(m[1:3, 2:])    # rows 1–2, columns 2 to the end
print(m[::2, ::2])   # every other row and column
print(m[-1, -1])     # last element
```

## Boolean masks

Comparing an array produces an array of booleans — a **mask** — which can select elements. Combine conditions with `&` (and), `|` (or) and `~` (not), with parentheses:

```python runtime=python-data
import numpy as np

temps = np.array([12.5, 18.0, 25.3, 31.2, 8.7, 22.1, 29.9])
hot = temps > 25
print(hot)
print(temps[hot], hot.sum(), "hot days")          # True counts as 1
print(temps[(temps > 10) & (temps < 25)])
print(np.where(temps > 25, "hot", "ok"))          # choose per element
clipped = temps.copy()
clipped[clipped > 30] = 30                        # assign through a mask
print(clipped)
```

## Fancy indexing

An array of indexes picks those positions, in that order:

```python runtime=python-data
import numpy as np

names = np.array(["ada", "bob", "cy", "dee"])
scores = np.array([88, 72, 95, 60])
order = np.argsort(scores)[::-1]          # indexes that sort descending
print(names[order], scores[order])
print(names[[0, 2]])
```

## Views and copies

Basic slices are **views**: they share memory with the original, so modifying a slice modifies the array. Masks and fancy indexing return **copies**. Call `.copy()` when you need an independent array.

```python runtime=python-data
import numpy as np

a = np.arange(6)
view = a[1:4]
view[0] = 99
copy = a[a > 3]
copy[0] = -1
print(a, view, copy)
```

```quiz id=np-idx-q1 type=single skill=np-indexing
? `m` is a 4×5 array. What is `m[:, 1:3].shape`?
+ `(4, 2)`
- `(2, 5)`
- `(4, 3)`
- `(3, 2)`
> All rows, columns 1 and 2.
```

```quiz id=np-idx-q2 type=multiple skill=np-indexing
? Which expressions select the values of `a` between 10 and 20 (inclusive)?
+ `a[(a >= 10) & (a <= 20)]`
+ `a[np.logical_and(a >= 10, a <= 20)]`
- `a[a >= 10 and a <= 20]`
- `a[10:20]`
> Element-wise logic needs & (or np.logical_and); `and` doesn't work on arrays, and a[10:20] slices by position.
```

```exercise
np-ex-grades
```

> [!SUMMARY]
> - `m[rows, cols]` slices each dimension; slices are views.
> - Boolean masks filter and assign; combine with `&`, `|`, `~` and parentheses; `np.where` chooses per element.
> - Fancy indexing (`a[[0, 2]]`, `argsort`) returns copies.
