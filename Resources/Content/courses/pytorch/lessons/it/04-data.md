## Dataset e DataLoader

I dati reali non stanno in un'unica operazione su un tensore. Un **Dataset** dice quanti esempi ci sono e come ottenere l'esempio `i`; un **DataLoader** li raggruppa in batch, li rimescola e (facoltativamente) li carica in parallelo.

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

Il ciclo di addestramento scorre poi il loader per ogni **epoca** (un passaggio sui dati), facendo un passo dell'ottimizzatore per **batch**. I mini-batch danno aggiornamenti frequenti e stanno in memoria; rimescolare (`shuffle=True`) impedisce al modello di imparare l'ordine dei dati.

## Divisione addestramento/validazione e modalità di valutazione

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

## Salvare e caricare

Salva lo **state dict** (un dizionario di tensori dei parametri), non l'intero oggetto:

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

Per riprendere l'addestramento, salva anche lo state dict dell'ottimizzatore e il numero dell'epoca.

```quiz id=pt-data-q1 type=single skill=pt-data
? Un dataset ha 1.000 esempi e `batch_size=100`. Quanti passi dell'ottimizzatore avvengono in 5 epoche?
+ 50
- 5
- 100
- 5.000
> 10 batch per epoca × 5 epoche.
```

```quiz id=pt-data-q2 type=single skill=pt-data
? Che cosa dovresti salvare per riusare in seguito i pesi di un modello addestrato?
+ `model.state_dict()`
- `print(model)`
- `model.parameters` (il metodo stesso)
- Solo il valore della loss
> Lo state dict contiene ogni tensore appreso e si carica in un modello appena costruito.
```

```exercise
pt-ex-dataset
```

> [!SUMMARY]
> - `Dataset` (`__len__`, `__getitem__`) + `DataLoader` (batch, rimescolamento).
> - Le epoche scorrono i batch; passa da `model.train()` a `model.eval()` quando serve.
> - Salva e carica gli `state_dict` per i pesi (più lo stato dell'ottimizzatore per riprendere).
