## Models are modules

`torch.nn.Module` is the base class for models and layers. You declare layers in `__init__` (their weights become **parameters** automatically) and describe the computation in `forward`. Calling the model runs `forward`.

```python runtime=python-torch
import torch
from torch import nn

class TinyNet(nn.Module):
    def __init__(self):
        super().__init__()
        self.hidden = nn.Linear(2, 8)
        self.output = nn.Linear(8, 1)

    def forward(self, x):
        return self.output(torch.relu(self.hidden(x)))

torch.manual_seed(0)
model = TinyNet()
print(model)
print(sum(p.numel() for p in model.parameters()), "parameters")
print(model(torch.zeros(4, 2)).shape)          # a batch of 4 examples → 4 outputs
```

`nn.Sequential(nn.Linear(2, 8), nn.ReLU(), nn.Linear(8, 1))` builds the same network without a class when the computation is a simple chain.

## The training loop

Every PyTorch training loop has the same five steps:

```python runtime=python-torch
import torch
from torch import nn

torch.manual_seed(0)
# XOR: not linearly separable, so it needs a hidden layer
X = torch.tensor([[0.0, 0.0], [0.0, 1.0], [1.0, 0.0], [1.0, 1.0]])
y = torch.tensor([[0.0], [1.0], [1.0], [0.0]])

model = nn.Sequential(nn.Linear(2, 8), nn.Tanh(), nn.Linear(8, 1))
loss_fn = nn.BCEWithLogitsLoss()                      # binary classification on raw scores (logits)
optimizer = torch.optim.Adam(model.parameters(), lr=0.05)

for epoch in range(500):
    logits = model(X)                 # 1. forward pass
    loss = loss_fn(logits, y)         # 2. compute the loss
    optimizer.zero_grad()             # 3. reset gradients
    loss.backward()                   # 4. backpropagate
    optimizer.step()                  # 5. update parameters

with torch.no_grad():
    predictions = (torch.sigmoid(model(X)) > 0.5).int().flatten().tolist()
print("predictions:", predictions, "final loss below 0.05:", loss.item() < 0.05)
```

## Choosing loss and optimizer

| Task | Output layer | Loss |
|------|--------------|------|
| regression | `Linear(…, 1)` | `nn.MSELoss` |
| binary classification | `Linear(…, 1)` (logits) | `nn.BCEWithLogitsLoss` |
| multi-class | `Linear(…, classes)` (logits) | `nn.CrossEntropyLoss` (targets are class indices) |

`SGD` (optionally with momentum) and `Adam` are the usual optimizers; Adam adapts the step size per parameter and is a forgiving default.

```quiz id=pt-mod-q1 type=multiple skill=pt-modules
? Which steps belong in every training iteration?
+ `optimizer.zero_grad()`
+ `loss.backward()`
+ `optimizer.step()`
- `torch.manual_seed(0)`
> Seeding is done once for reproducibility, not every step.
```

```quiz id=pt-mod-q2 type=single skill=pt-modules
? A model classifies images into 10 classes. Which loss fits its raw outputs?
+ `nn.CrossEntropyLoss`
- `nn.MSELoss`
- `nn.BCEWithLogitsLoss` with one output
- `nn.L1Loss`
> CrossEntropyLoss combines log-softmax and negative log-likelihood over class logits.
```

```exercise
pt-ex-train-loop
```

> [!SUMMARY]
> - Subclass `nn.Module` (or use `nn.Sequential`); layers' weights are parameters.
> - Loop: forward → loss → `zero_grad` → `backward` → `step`.
> - Match the loss to the task; Adam is a robust default optimizer.
