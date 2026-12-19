## The chain rule, organised

Training needs the gradient of the loss with respect to **every** weight. In a network, a weight influences the loss through a chain of operations, so its gradient is a product of local derivatives (the **chain rule**). **Backpropagation** computes them efficiently: one pass forward to compute values, one pass backward from the loss, reusing intermediate results.

For a single neuron `ŷ = σ(w·x + b)` with loss `L = (ŷ − y)²`:

```
dL/dŷ = 2(ŷ − y)
dŷ/dz = σ(z)(1 − σ(z))          (derivative of the sigmoid)
dz/dw = x,  dz/db = 1
dL/dw = dL/dŷ · dŷ/dz · x
```

## A two-layer network, no framework

This network learns XOR with 2 inputs, 3 hidden tanh neurons and a sigmoid output — every gradient written out by hand:

```python
import math
import random

random.seed(1)
data = [([0, 0], 0), ([0, 1], 1), ([1, 0], 1), ([1, 1], 0)]
H = 3
w1 = [[random.uniform(-1, 1) for _ in range(2)] for _ in range(H)]
b1 = [0.0] * H
w2 = [random.uniform(-1, 1) for _ in range(H)]
b2 = 0.0
sigmoid = lambda z: 1 / (1 + math.exp(-z))
lr = 0.5

for epoch in range(3000):
    total = 0.0
    for x, y in data:
        # forward
        h = [math.tanh(sum(w1[j][i] * x[i] for i in range(2)) + b1[j]) for j in range(H)]
        out = sigmoid(sum(w2[j] * h[j] for j in range(H)) + b2)
        total += (out - y) ** 2
        # backward
        d_out = 2 * (out - y) * out * (1 - out)                 # dL/dz at the output
        d_h = [d_out * w2[j] * (1 - h[j] ** 2) for j in range(H)]   # through w2 and tanh
        for j in range(H):
            w2[j] -= lr * d_out * h[j]
            b1[j] -= lr * d_h[j]
            for i in range(2):
                w1[j][i] -= lr * d_h[j] * x[i]
        b2 -= lr * d_out
    if epoch % 1000 == 0:
        print(f"epoch {epoch}: loss {total / 4:.4f}")

for x, y in data:
    h = [math.tanh(sum(w1[j][i] * x[i] for i in range(2)) + b1[j]) for j in range(H)]
    out = sigmoid(sum(w2[j] * h[j] for j in range(H)) + b2)
    print(x, "→", round(out, 2), "(target", y, ")")
```

Frameworks like PyTorch do exactly this, automatically and for any graph of operations (autograd) — but now you know what `loss.backward()` computes.

## Problems the chain rule creates

Multiplying many local derivatives can make gradients **vanish** (many numbers < 1, e.g. saturated sigmoids) or **explode** (numbers > 1). ReLU activations, careful weight initialisation, normalisation layers and residual connections are the standard remedies.

```quiz id=dl-bp-q1 type=single skill=dl-backprop
? In `L = (σ(w·x) − y)²`, which factor does *not* appear in dL/dw?
+ y²
- 2(σ(w·x) − y)
- σ'(w·x)
- x
> The chain rule multiplies dL/dŷ, dŷ/dz and dz/dw = x.
```

```quiz id=dl-bp-q2 type=truefalse skill=dl-backprop
? Backpropagation computes all parameter gradients with one forward pass and one backward pass.
= true
> That efficiency is what makes training large networks feasible.
```

```exercise
dl-ex-backprop
```

> [!SUMMARY]
> - Backpropagation = chain rule from the loss backwards through every layer.
> - Each layer contributes a local derivative; gradients are products of them.
> - Vanishing/exploding gradients are tamed with ReLU, initialisation, normalisation and residuals.
