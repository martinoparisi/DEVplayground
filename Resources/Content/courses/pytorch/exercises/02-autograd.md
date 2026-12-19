---
id: pt-ex-autograd
title: Gradients with autograd
kind: write
difficulty: intermediate
runtime: python-torch
lesson: pt-autograd
skills: pt-autograd
---
## Description
Write `minimize(start, lr=0.1, steps=100)` that finds the minimum of `f(x) = (x - 3)² + 2` by gradient descent using **autograd** (not a hand-written derivative). Start at `start`, update `x` inside `torch.no_grad()`, reset the gradient each step, and return `(x, f(x))` rounded to 3 decimals.

Also write `gradient_at(x)` returning `df/dx` at `x` computed with `backward()`.

## Objective
Use requires_grad, backward, .grad, no_grad and zero_ correctly.

## Starter
```python
import torch

def gradient_at(x):
    return 2 * (x - 3)

def minimize(start, lr=0.1, steps=100):
    return start, (start - 3) ** 2 + 2
```

## Solution
```python
import torch

def f(x):
    return (x - 3) ** 2 + 2

def gradient_at(x):
    t = torch.tensor(float(x), requires_grad=True)
    f(t).backward()
    return round(t.grad.item(), 3)

def minimize(start, lr=0.1, steps=100):
    x = torch.tensor(float(start), requires_grad=True)
    for _ in range(steps):
        loss = f(x)
        loss.backward()
        with torch.no_grad():
            x -= lr * x.grad
        x.grad.zero_()
    return round(x.item(), 3), round(f(x).item(), 3)
```

## Explanation
Autograd computes `df/dx = 2(x − 3)` from the recorded operations. Updating inside `no_grad` keeps the update out of the graph, and zeroing prevents gradients from piling up across steps.

## Hints
1. `torch.tensor(float(x), requires_grad=True)`, compute `f`, call `.backward()`, read `.grad`.
2. In the loop: forward, backward, update in `torch.no_grad()`, then `x.grad.zero_()`.
3. Round with `round(t.item(), 3)`.

## Tests
```test name="Gradient and minimum"
@@append
print(gradient_at(0), gradient_at(5))
print(minimize(-4.0))
@@expect
-6.0 4.0
(3.0, 2.0)
```
```test name="Uses autograd" hidden
@@append
import inspect
source = inspect.getsource(gradient_at) + inspect.getsource(minimize)
print("backward" in source, "no_grad" in source)
@@expect
True True
```
