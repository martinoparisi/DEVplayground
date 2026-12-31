## Tensors

PyTorch is the most widely used deep-learning framework in research and increasingly in production. Its core data structure is the **tensor**: an n-dimensional array like NumPy's, which can also live on a GPU and record operations for automatic differentiation.

> [!NOTE] Packages needed
> These examples need PyTorch. Install it once in **Settings › Runtimes › Python + PyTorch** (CPU build, into Dev Playground's own environment).

```python runtime=python-torch
import torch

a = torch.tensor([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
print(a.shape, a.dtype, a.device)
print(torch.zeros(2, 3), torch.ones(3), torch.arange(5))
print(torch.eye(2), torch.full((2, 2), 7))

torch.manual_seed(0)                     # reproducible random numbers
r = torch.randn(2, 2)                    # normal distribution
print(r.shape, r.dtype)
```

## Operations

Arithmetic is element-wise and broadcasts like NumPy; `@` is matrix multiplication:

```python runtime=python-torch
import torch

x = torch.tensor([[1.0, 2.0], [3.0, 4.0]])
w = torch.tensor([[0.5], [-1.0]])
print(x * 2 + 1)
print(x @ w)                                  # (2,2) @ (2,1) → (2,1)
print(x.sum(), x.mean(dim=0), x.max(dim=1).values)
print(x.T, x.reshape(4), x.unsqueeze(0).shape)
print(torch.cat([x, x], dim=0).shape, torch.stack([x, x]).shape)
```

`dim` plays the role of NumPy's `axis`. `unsqueeze` adds a size-1 dimension — useful to turn one example into a batch of one.

## NumPy interoperability and devices

```python runtime=python-torch
import numpy as np
import torch

array = np.array([1.5, 2.5, 3.5])
t = torch.from_numpy(array)                   # shares memory with the NumPy array
t *= 2
print(array, t.dtype)
print(torch.tensor([1, 2]).numpy())

device = "cuda" if torch.cuda.is_available() else ("mps" if torch.backends.mps.is_available() else "cpu")
print("an accelerator is", "available" if device != "cpu" else "not used here")
```

On a Mac with Apple silicon, `"mps"` runs tensors on the GPU; inside Dev Playground everything runs on the CPU, which is plenty for learning.

```quiz id=pt-tensor-q1 type=single skill=pt-tensors
? What is the shape of `torch.ones(3, 4) @ torch.ones(4, 2)`?
+ `(3, 2)`
- `(3, 4)`
- `(4, 4)`
- An error
> Matrix multiplication: (3×4) @ (4×2) = (3×2).
```

```quiz id=pt-tensor-q2 type=single skill=pt-tensors
? `x` has shape (5,). What shape does `x.unsqueeze(0)` have?
+ `(1, 5)`
- `(5, 1)`
- `(5,)`
- `(0, 5)`
> A new dimension of size 1 is inserted at position 0.
```

```exercise
pt-ex-tensors
```

> [!SUMMARY]
> - Tensors are n-d arrays with dtype, shape and device.
> - Element-wise ops broadcast; `@` multiplies matrices; `dim` selects the axis.
> - `from_numpy` shares memory; `.to(device)` moves tensors to accelerators.
