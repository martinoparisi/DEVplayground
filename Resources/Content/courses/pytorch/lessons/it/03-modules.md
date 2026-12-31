## I modelli sono moduli

`torch.nn.Module` è la classe base per modelli e strati. Dichiari gli strati in `__init__` (i loro pesi diventano automaticamente **parametri**) e descrivi il calcolo in `forward`. Chiamare il modello esegue `forward`.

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

`nn.Sequential(nn.Linear(2, 8), nn.ReLU(), nn.Linear(8, 1))` costruisce la stessa rete senza una classe quando il calcolo è una semplice catena.

## Il ciclo di addestramento

Ogni ciclo di addestramento di PyTorch ha gli stessi cinque passi:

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

## Scegliere loss e ottimizzatore

| Compito | Strato di output | Loss |
|------|--------------|------|
| regressione | `Linear(…, 1)` | `nn.MSELoss` |
| classificazione binaria | `Linear(…, 1)` (logit) | `nn.BCEWithLogitsLoss` |
| più classi | `Linear(…, classi)` (logit) | `nn.CrossEntropyLoss` (i target sono indici di classe) |

`SGD` (eventualmente con momentum) e `Adam` sono gli ottimizzatori abituali; Adam adatta il passo per ogni parametro ed è una scelta predefinita indulgente.

```quiz id=pt-mod-q1 type=multiple skill=pt-modules
? Quali passi fanno parte di ogni iterazione di addestramento?
+ `optimizer.zero_grad()`
+ `loss.backward()`
+ `optimizer.step()`
- `torch.manual_seed(0)`
> Il seed si imposta una volta per la riproducibilità, non a ogni passo.
```

```quiz id=pt-mod-q2 type=single skill=pt-modules
? Un modello classifica immagini in 10 classi. Quale loss si adatta ai suoi output grezzi?
+ `nn.CrossEntropyLoss`
- `nn.MSELoss`
- `nn.BCEWithLogitsLoss` con un solo output
- `nn.L1Loss`
> CrossEntropyLoss combina log-softmax e log-verosimiglianza negativa sui logit delle classi.
```

```exercise
pt-ex-train-loop
```

> [!SUMMARY]
> - Estendi `nn.Module` (o usa `nn.Sequential`); i pesi degli strati sono parametri.
> - Ciclo: forward → loss → `zero_grad` → `backward` → `step`.
> - Abbina la loss al compito; Adam è un ottimizzatore predefinito robusto.
