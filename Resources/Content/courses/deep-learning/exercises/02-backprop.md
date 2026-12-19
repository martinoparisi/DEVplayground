---
id: dl-ex-backprop
title: Gradients of one neuron
kind: write
difficulty: intermediate
runtime: python
lesson: dl-backprop
skills: dl-backprop
---
## Description
For a single sigmoid neuron `ŷ = σ(w·x + b)` with loss `L = (ŷ − y)²`, write `gradients(w, b, x, y)` returning `(dL/dw list, dL/db)` rounded to 4 decimals, using the chain rule (no numerical approximation).

Then write `numeric_check(w, b, x, y, eps=1e-6)` that estimates `dL/db` with a central difference `(L(b+eps) − L(b−eps)) / (2·eps)` and returns it rounded to 4 decimals — it should match.

## Objective
Apply the chain rule through an activation and a loss.

## Starter
```python
import math

def gradients(w, b, x, y):
    return [0.0 for _ in w], 0.0

def numeric_check(w, b, x, y, eps=1e-6):
    return 0.0
```

## Solution
```python
import math

def sigmoid(z):
    return 1 / (1 + math.exp(-z))

def loss(w, b, x, y):
    return (sigmoid(sum(wi * xi for wi, xi in zip(w, x)) + b) - y) ** 2

def gradients(w, b, x, y):
    out = sigmoid(sum(wi * xi for wi, xi in zip(w, x)) + b)
    d_z = 2 * (out - y) * out * (1 - out)
    return [round(d_z * xi, 4) for xi in x], round(d_z, 4)

def numeric_check(w, b, x, y, eps=1e-6):
    return round((loss(w, b + eps, x, y) - loss(w, b - eps, x, y)) / (2 * eps), 4)
```

## Explanation
`dL/dz = 2(ŷ − y) · σ(z)(1 − σ(z))`; then `dL/dwᵢ = dL/dz · xᵢ` and `dL/db = dL/dz`. A numerical check (gradient checking) is how you verify hand-written backpropagation.

## Hints
1. Compute the output, then `d_z = 2 * (out - y) * out * (1 - out)`.
2. Multiply by each input for the weight gradients.
3. The numeric check evaluates the loss at `b + eps` and `b − eps`.

## Tests
```test name="Analytic matches numeric"
@@append
print(gradients([0.5, -0.25], 0.1, [2.0, 4.0], 1))
print(numeric_check([0.5, -0.25], 0.1, [2.0, 4.0], 1))
@@expect
([-0.4738, -0.9477], -0.2369)
-0.2369
```
