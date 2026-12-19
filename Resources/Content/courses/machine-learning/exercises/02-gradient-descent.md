---
id: ml-ex-gradient-descent
title: Gradient descent with NumPy
kind: write
difficulty: intermediate
runtime: python-data
lesson: ml-regression
skills: ml-regression
---
## Description
Write `fit_linear(x, y, lr=0.1, steps=2000)` that trains `ŷ = w·x + b` by batch gradient descent on the mean squared error, using NumPy arrays (no Python loop over the data — only the loop over steps). Start from `w = b = 0` and return `(w, b, final_mse)` rounded to 3 decimals.

## Objective
Translate the gradient formulas into vectorized code.

## Starter
```python
import numpy as np

def fit_linear(x, y, lr=0.1, steps=2000):
    return 0.0, 0.0, 0.0
```

## Solution
```python
import numpy as np

def fit_linear(x, y, lr=0.1, steps=2000):
    x = np.asarray(x, dtype=float)
    y = np.asarray(y, dtype=float)
    w = b = 0.0
    for _ in range(steps):
        error = w * x + b - y
        w -= lr * 2 * np.mean(error * x)
        b -= lr * 2 * np.mean(error)
    mse = np.mean((w * x + b - y) ** 2)
    return round(float(w), 3), round(float(b), 3), round(float(mse), 3)
```

## Explanation
`error` is a vector of residuals; the gradients are the means of `2·error·x` and `2·error`. After enough steps the parameters converge to the least-squares solution.

## Hints
1. Convert inputs with `np.asarray(..., dtype=float)`.
2. `error = w * x + b - y`, then update with `np.mean(error * x)` and `np.mean(error)`.
3. Compute the final MSE and round everything to 3 decimals.

## Tests
```test name="Recovers a line"
@@append
x = np.linspace(0, 1, 11)
print(fit_linear(x, 3 * x + 2))
@@expect
(3.0, 2.0, 0.0)
```
```test name="Noisy data" hidden
@@append
print(fit_linear([0, 1, 2, 3], [1, 3, 2, 5], lr=0.05, steps=5000))
@@expect
(1.1, 1.1, 0.675)
```
