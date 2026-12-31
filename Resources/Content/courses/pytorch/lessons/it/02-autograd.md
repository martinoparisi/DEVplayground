## Gradienti gratis

Addestrare un modello significa seguire il gradiente di una loss. Ricavare i gradienti a mano (come nel corso di ML) diventa impossibile per reti con milioni di parametri. L'**autograd** di PyTorch registra ogni operazione sui tensori che hanno `requires_grad=True`, costruendo un grafo; `loss.backward()` calcola poi tutti i gradienti con la regola della catena.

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

## I gradienti si accumulano

Chiamare di nuovo `backward()` **somma** a `.grad`. Per questo i cicli di addestramento azzerano i gradienti prima di ogni passo:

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

## Aggiornare i parametri a mano

L'aggiornamento dei parametri non deve essere registrato nel grafo, quindi avviene dentro `torch.no_grad()`:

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

Lo stesso contesto `no_grad` si usa per l'inferenza: salta la costruzione del grafo, risparmiando memoria e tempo.

```quiz id=pt-ag-q1 type=single skill=pt-autograd
? `x = torch.tensor(2.0, requires_grad=True); (x ** 3).backward()`. Quanto vale `x.grad`?
+ 12
- 8
- 6
- 3
> d/dx x³ = 3x² = 12 per x = 2.
```

```quiz id=pt-ag-q2 type=truefalse skill=pt-autograd
? Chiamare `loss.backward()` due volte senza azzerare i gradienti somma i due gradienti in `.grad`.
= true
> I gradienti si accumulano di proposito (utile per grandi batch virtuali), quindi i cicli di addestramento li azzerano a ogni passo.
```

```exercise
pt-ex-autograd
```

> [!SUMMARY]
> - `requires_grad=True` + operazioni costruiscono un grafo; `backward()` riempie `.grad`.
> - I gradienti si accumulano: azzerali a ogni passo.
> - Aggiorna i parametri ed esegui l'inferenza dentro `torch.no_grad()`.
