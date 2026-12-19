## Gradients for free

Training a model means following the gradient of a loss. Deriving gradients by hand (as in the ML course) becomes impossible for networks with millions of parameters. PyTorch's **autograd** records every operation on tensors that have `requires_grad=True`, building a graph; `loss.backward()` then computes all gradients with the chain rule.

```python runtime=python-torch
import torch

x = torch.tensor(3.0, requires_grad=True)
y = x ** 2 + 2 * x + 1          # y = (x + 1)²
y.backward()                    # dy/dx = 2x + 2
print(y.item(), x.grad.item())

w = torch.tensor([1.0, -2.0], requires_grad=True)
inputs = torch.tensor([3.0, 4.0])
loss = ((w * inputs).sum() - 1.0) ** 2
loss.backward()
print(loss.item(), w.grad)      # d/dw of (w·x − 1)² = 2(w·x − 1)·x
```

## Gradients accumulate

Calling `backward()` again **adds** to `.grad`. Training loops therefore reset gradients before each step:

```python runtime=python-torch
import torch

w = torch.tensor(2.0, requires_grad=True)
for step in range(3):
    loss = (w * 3 - 3) ** 2
    loss.backward()
    print(f"step {step}: grad {w.grad.item():.1f}")
# without resetting, the gradient keeps growing: 18, 36, 54
w.grad.zero_()
print("after zero_:", w.grad.item())
```

## Updating parameters by hand

The parameter update itself must not be recorded in the graph, so it happens inside `torch.no_grad()`:

```python runtime=python-torch
import torch

torch.manual_seed(0)
x = torch.linspace(0, 1, 20)
y = 4 * x - 1
w = torch.zeros(1, requires_grad=True)
b = torch.zeros(1, requires_grad=True)
for step in range(500):
    loss = ((w * x + b - y) ** 2).mean()
    loss.backward()
    with torch.no_grad():
        w -= 0.5 * w.grad
        b -= 0.5 * b.grad
    w.grad.zero_()
    b.grad.zero_()
print(f"w={w.item():.2f} b={b.item():.2f} loss={loss.item():.5f}")
```

The same `no_grad` context is used for inference: it skips graph construction, saving memory and time.

```quiz id=pt-ag-q1 type=single skill=pt-autograd
? `x = torch.tensor(2.0, requires_grad=True); (x ** 3).backward()`. What is `x.grad`?
+ 12
- 8
- 6
- 3
> d/dx x³ = 3x² = 12 at x = 2.
```

```quiz id=pt-ag-q2 type=truefalse skill=pt-autograd
? Calling `loss.backward()` twice without zeroing gradients adds the two gradients together in `.grad`.
= true
> Gradients accumulate by design (useful for large virtual batches), so training loops zero them every step.
```

```exercise
pt-ex-autograd
```

> [!SUMMARY]
> - `requires_grad=True` + operations build a graph; `backward()` fills `.grad`.
> - Gradients accumulate: zero them every step.
> - Update parameters and run inference inside `torch.no_grad()`.
