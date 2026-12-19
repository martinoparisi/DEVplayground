## Adattarsi all'insieme di addestramento è la parte facile

Una rete con abbastanza parametri può memorizzare qualsiasi insieme di addestramento — anche puro rumore. Ciò che conta è la **generalizzazione**: le prestazioni su dati nuovi. Durante l'addestramento osserva due curve: la loss di addestramento e quella di **validazione**. Quando la loss di validazione smette di scendere e inizia a salire mentre quella di addestramento continua a calare, il modello sta andando in overfitting.

```python runtime=python-torch
import torch
from torch import nn

torch.manual_seed(0)
x = torch.linspace(-1, 1, 30).unsqueeze(1)
y = x ** 3 + 0.1 * torch.randn_like(x)                     # a simple curve plus noise
x_val = torch.linspace(-0.97, 0.97, 30).unsqueeze(1)
y_val = x_val ** 3

def run(weight_decay, dropout):
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(1, 128), nn.ReLU(), nn.Dropout(dropout), nn.Linear(128, 128), nn.ReLU(), nn.Linear(128, 1))
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01, weight_decay=weight_decay)
    for _ in range(1500):
        model.train()
        loss = nn.functional.mse_loss(model(x), y)
        optimizer.zero_grad(); loss.backward(); optimizer.step()
    model.eval()
    with torch.no_grad():
        return loss.item(), nn.functional.mse_loss(model(x_val), y_val).item()

plain = run(0.0, 0.0)
regularised = run(1e-3, 0.2)
print(f"no regularisation: train {plain[0]:.4f}  validation {plain[1]:.4f}")
print(f"dropout + decay:   train {regularised[0]:.4f}  validation {regularised[1]:.4f}")
print("regularised model fits the training noise less:", regularised[0] > plain[0])
```

## Gli strumenti di regolarizzazione

- **Più dati** (o **data augmentation**: immagini capovolte/ritagliate, rumore) — la soluzione più efficace.
- **Weight decay** (regolarizzazione L2): penalizza i pesi grandi, preferendo funzioni più lisce.
- **Dropout**: azzera a caso delle attivazioni durante l'addestramento, così la rete non può dipendere da una singola unità. Viene disattivato in `model.eval()`.
- **Early stopping**: tieni i pesi dell'epoca con la migliore loss di validazione.
- **Modelli più piccoli**: meno parametri, meno capacità di memorizzare.

## Normalizzazione e inizializzazione

L'addestramento è più facile quando ogni strato riceve input con una scala stabile. La **batch normalization** e la **layer normalization** ricentrano e riscalano le attivazioni dentro la rete; una buona **inizializzazione** (Kaiming/He per ReLU) fa partire i pesi alla scala giusta. Entrambe riducono i gradienti che svaniscono o esplodono e permettono learning rate più alti.

```quiz id=dl-gen-q1 type=single skill=dl-generalisation
? La loss di addestramento continua a scendere; quella di validazione ha toccato il minimo all'epoca 12 e da allora è salita. Che cosa fai?
+ Usi i pesi dell'epoca 12 (early stopping) e/o aggiungi regolarizzazione
- Addestri per molte altre epoche
- Aumenti il learning rate
- Togli l'insieme di validazione
> Una loss di validazione che sale mentre quella di addestramento scende è overfitting.
```

```quiz id=dl-gen-q2 type=truefalse skill=dl-generalisation
? Il dropout è attivo durante l'inferenza in modalità `model.eval()`.
= false
> eval() disattiva il dropout così le previsioni sono deterministiche e usano l'intera rete.
```

```exercise
dl-ex-softmax
```

> [!SUMMARY]
> - Osserva la loss di validazione: un divario crescente rispetto a quella di addestramento significa overfitting.
> - Regolarizza con dati in più/aumentati, weight decay, dropout, early stopping, modelli più piccoli.
> - Gli strati di normalizzazione e un'inizializzazione corretta mantengono stabile l'addestramento.
