---
id: pt-ex-train-loop
title: Train a classifier
kind: write
difficulty: intermediate
runtime: python-torch
lesson: pt-modules
skills: pt-modules
---
## Description
Points inside a circle of radius 1 are class 1, outside class 0. The starter generates the data. Write `train(X, y)` that builds `nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 1))`, trains it for 300 epochs on the full batch with `BCEWithLogitsLoss` and `Adam(lr=0.05)`, and returns the trained model. The test prints the training accuracy (it must be at least 0.95).

Call `torch.manual_seed(0)` at the start of `train` so results are reproducible.

## Objective
Write the standard PyTorch training loop.

## Starter
```python
import torch
from torch import nn

torch.manual_seed(1)
X = torch.rand(400, 2) * 4 - 2
y = (X.pow(2).sum(dim=1, keepdim=True) < 1).float()

def train(X, y):
    return nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 1))
```

## Solution
```python
import torch
from torch import nn

torch.manual_seed(1)
X = torch.rand(400, 2) * 4 - 2
y = (X.pow(2).sum(dim=1, keepdim=True) < 1).float()

def train(X, y):
    torch.manual_seed(0)
    model = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 1))
    loss_fn = nn.BCEWithLogitsLoss()
    optimizer = torch.optim.Adam(model.parameters(), lr=0.05)
    for _ in range(300):
        loss = loss_fn(model(X), y)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
    return model
```

## Explanation
The hidden ReLU layer lets the network bend its decision boundary into a (rough) circle, which a single linear layer can't do. Each epoch performs the five standard steps.

## Hints
1. Create the model, `nn.BCEWithLogitsLoss()` and `torch.optim.Adam(model.parameters(), lr=0.05)`.
2. Loop 300 times: forward, loss, `zero_grad`, `backward`, `step`.
3. Return the model.

## Tests
```test name="Accuracy"
@@append
model = train(X, y)
with torch.no_grad():
    accuracy = ((model(X) > 0).float() == y).float().mean().item()
print("accurate:", accuracy >= 0.95)
@@expect
accurate: True
```
