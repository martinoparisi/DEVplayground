## Dataset and DataLoader

Real data doesn't fit in one tensor operation. A **Dataset** says how many examples there are and how to get example `i`; a **DataLoader** batches, shuffles and (optionally) loads in parallel.

```python runtime=python-torch
import torch
from torch.utils.data import DataLoader, Dataset

class SquaresDataset(Dataset):
    def __init__(self, n):
        self.x = torch.arange(n, dtype=torch.float32).unsqueeze(1)
        self.y = self.x ** 2

    def __len__(self):
        return len(self.x)

    def __getitem__(self, index):
        return self.x[index], self.y[index]

dataset = SquaresDataset(10)
print(len(dataset), dataset[3])

loader = DataLoader(dataset, batch_size=4, shuffle=False)
for batch_x, batch_y in loader:
    print(batch_x.shape, batch_y.flatten().tolist())
```

The training loop then iterates over the loader for each **epoch** (one pass over the data), doing one optimizer step per **batch**. Mini-batches give frequent updates and fit in memory; shuffling (`shuffle=True`) prevents the model from learning the order of the data.

## Train / validation split and evaluation mode

```python runtime=python-torch
import torch
from torch import nn
from torch.utils.data import DataLoader, TensorDataset, random_split

torch.manual_seed(0)
X = torch.rand(200, 1) * 4 - 2
y = 3 * X + 0.5 + 0.1 * torch.randn(200, 1)
train_set, val_set = random_split(TensorDataset(X, y), [160, 40], generator=torch.Generator().manual_seed(0))
train_loader = DataLoader(train_set, batch_size=32, shuffle=True, generator=torch.Generator().manual_seed(0))

model = nn.Linear(1, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
loss_fn = nn.MSELoss()
for epoch in range(30):
    model.train()
    for xb, yb in train_loader:
        optimizer.zero_grad()
        loss_fn(model(xb), yb).backward()
        optimizer.step()

model.eval()                                     # switches off dropout/batch-norm training behaviour
with torch.no_grad():
    val_x, val_y = val_set[:]
    print("validation MSE below 0.02:", loss_fn(model(val_x), val_y).item() < 0.02)
print(f"learned y ≈ {model.weight.item():.2f}x + {model.bias.item():.2f}")
```

## Saving and loading

Save the **state dict** (a dictionary of parameter tensors), not the whole object:

```python runtime=python-torch
import torch
from torch import nn

model = nn.Linear(3, 1)
torch.save(model.state_dict(), "model.pt")

restored = nn.Linear(3, 1)
restored.load_state_dict(torch.load("model.pt"))
same = all(torch.equal(a, b) for a, b in zip(model.state_dict().values(), restored.state_dict().values()))
print("restored weights identical:", same)
```

For resuming training, also save the optimizer's state dict and the epoch number.

```quiz id=pt-data-q1 type=single skill=pt-data
? A dataset has 1,000 examples and `batch_size=100`. How many optimizer steps happen in 5 epochs?
+ 50
- 5
- 100
- 5,000
> 10 batches per epoch × 5 epochs.
```

```quiz id=pt-data-q2 type=single skill=pt-data
? What should you save to reuse a trained model's weights later?
+ `model.state_dict()`
- `print(model)`
- `model.parameters` (the method itself)
- Only the loss value
> The state dict contains every learned tensor and loads into a freshly built model.
```

```exercise
pt-ex-dataset
```

> [!SUMMARY]
> - `Dataset` (`__len__`, `__getitem__`) + `DataLoader` (batching, shuffling).
> - Epochs iterate over batches; switch `model.train()`/`model.eval()` appropriately.
> - Save and load `state_dict`s for weights (plus optimizer state to resume).
