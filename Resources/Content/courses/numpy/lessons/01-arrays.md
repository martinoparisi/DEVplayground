## Why NumPy

Python lists are flexible but slow for numbers: each element is a full Python object and every operation goes through the interpreter. A NumPy **array** stores numbers of one type contiguously in memory, and operations run in compiled C loops — often 10–100× faster. NumPy is the foundation of pandas, scikit-learn, PyTorch and most of scientific Python.

> [!NOTE] Packages needed
> These examples need NumPy, pandas and Matplotlib. Install them once in **Settings › Runtimes › Python + NumPy, pandas, Matplotlib, scikit-learn**: they go into Dev Playground's own environment, not your system Python.

```python runtime=python-data
import numpy as np

a = np.array([3, 1, 4, 1, 5, 9, 2, 6])
print(a, a.dtype, a.shape, a.ndim)

m = np.array([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
print(m.shape, m.dtype, m.size)

print(np.zeros((2, 3)))
print(np.arange(0, 1, 0.25))         # like range, with float steps
print(np.linspace(0, 1, 5))          # 5 evenly spaced values including both ends
print(np.full((2, 2), 7), np.eye(2))
```

- `shape` is a tuple of dimension sizes; `ndim` the number of dimensions; `size` the element count.
- `dtype` is the element type: `int64`, `float64`, `bool`, … Mixing ints and floats upcasts to float.

## Reshaping

The same data can be viewed with a different shape, as long as the number of elements matches. `-1` means "work out this dimension":

```python runtime=python-data
import numpy as np

flat = np.arange(12)
grid = flat.reshape(3, 4)
print(grid)
print(grid.reshape(2, -1).shape, grid.T.shape)     # .T transposes
print(grid.ravel()[:5])                            # back to 1-D
stacked = np.vstack([np.ones(3), np.zeros(3)])
print(stacked, np.concatenate([np.ones(2), np.arange(3)]))
```

## Speed, measured

```python runtime=python-data
import time
import numpy as np

values = list(range(1_000_000))
array = np.arange(1_000_000)

start = time.perf_counter()
squares = [v * v for v in values]
python_time = time.perf_counter() - start

start = time.perf_counter()
squares_np = array * array
numpy_time = time.perf_counter() - start

print("same result:", squares[-1] == squares_np[-1])
print("numpy is faster:", numpy_time < python_time)
```

```quiz id=np-arrays-q1 type=single skill=np-arrays
? What is `np.arange(12).reshape(3, -1).shape`?
+ `(3, 4)`
- `(3, 12)`
- `(4, 3)`
- An error: -1 is not allowed
> 12 elements in 3 rows leaves 4 columns.
```

```quiz id=np-arrays-q2 type=single skill=np-arrays
? `np.array([1, 2, 3.5]).dtype` is…
+ float64
- int64
- object
- mixed
> Arrays have one dtype; the integer values are upcast to float.
```

```exercise
np-ex-stats
```

> [!SUMMARY]
> - An ndarray holds same-typed numbers contiguously; operations run in fast compiled loops.
> - `shape`, `dtype`, `ndim`, `size` describe it; `arange`, `linspace`, `zeros`, `ones`, `full`, `eye` create it.
> - `reshape` (with `-1`), `.T`, `ravel`, `vstack`, `concatenate` reorganise data.
