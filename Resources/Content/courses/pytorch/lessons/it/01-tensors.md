## Tensori

PyTorch è il framework di deep learning più usato nella ricerca e sempre di più in produzione. La sua struttura dati centrale è il **tensore**: un array a n dimensioni come quelli di NumPy, che può anche vivere su una GPU e registrare le operazioni per la differenziazione automatica.

> [!NOTE] Pacchetti necessari
> Questi esempi richiedono PyTorch. Installalo una volta in **Impostazioni › Runtime › Python + PyTorch** (build per CPU, nell'ambiente di Dev Playground).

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

## Operazioni

L'aritmetica è elemento per elemento e fa broadcasting come NumPy; `@` è la moltiplicazione tra matrici:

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

`dim` ha il ruolo dell'`axis` di NumPy. `unsqueeze` aggiunge una dimensione di valore 1 — utile per trasformare un singolo esempio in un batch da uno.

## Interoperabilità con NumPy e dispositivi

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

Su un Mac con Apple silicon, `"mps"` esegue i tensori sulla GPU; dentro Dev Playground tutto gira sulla CPU, che per imparare è più che sufficiente.

```quiz id=pt-tensor-q1 type=single skill=pt-tensors
? Qual è la forma di `torch.ones(3, 4) @ torch.ones(4, 2)`?
+ `(3, 2)`
- `(3, 4)`
- `(4, 4)`
- Un errore
> Moltiplicazione tra matrici: (3×4) @ (4×2) = (3×2).
```

```quiz id=pt-tensor-q2 type=single skill=pt-tensors
? `x` ha forma (5,). Che forma ha `x.unsqueeze(0)`?
+ `(1, 5)`
- `(5, 1)`
- `(5,)`
- `(0, 5)`
> Viene inserita una nuova dimensione di valore 1 nella posizione 0.
```

```exercise
pt-ex-tensors
```

> [!SUMMARY]
> - I tensori sono array n-d con dtype, forma e dispositivo.
> - Le operazioni elemento per elemento fanno broadcasting; `@` moltiplica le matrici; `dim` sceglie l'asse.
> - `from_numpy` condivide la memoria; `.to(device)` sposta i tensori sugli acceleratori.
