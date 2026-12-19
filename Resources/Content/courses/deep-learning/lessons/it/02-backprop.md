## La regola della catena, organizzata

L'addestramento ha bisogno del gradiente della loss rispetto a **ogni** peso. In una rete, un peso influenza la loss attraverso una catena di operazioni, quindi il suo gradiente è un prodotto di derivate locali (la **regola della catena**). La **backpropagation** le calcola in modo efficiente: un passaggio in avanti per calcolare i valori, un passaggio all'indietro a partire dalla loss, riusando i risultati intermedi.

Per un singolo neurone `ŷ = σ(w·x + b)` con loss `L = (ŷ − y)²`:

```
dL/dŷ = 2(ŷ − y)
dŷ/dz = σ(z)(1 − σ(z))          (derivative of the sigmoid)
dz/dw = x,  dz/db = 1
dL/dw = dL/dŷ · dŷ/dz · x
```

## Una rete a due strati, senza framework

Questa rete impara lo XOR con 2 input, 3 neuroni nascosti tanh e un output sigmoide — ogni gradiente scritto a mano:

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

Framework come PyTorch fanno esattamente questo, in automatico e per qualsiasi grafo di operazioni (autograd) — ma ora sai cosa calcola `loss.backward()`.

## I problemi creati dalla regola della catena

Moltiplicare molte derivate locali può far **svanire** i gradienti (tanti numeri < 1, per esempio sigmoidi saturate) o farli **esplodere** (numeri > 1). Le attivazioni ReLU, un'inizializzazione accurata dei pesi, gli strati di normalizzazione e le connessioni residue sono i rimedi standard.

```quiz id=dl-bp-q1 type=single skill=dl-backprop
? In `L = (σ(w·x) − y)²`, quale fattore *non* compare in dL/dw?
+ y²
- 2(σ(w·x) − y)
- σ'(w·x)
- x
> La regola della catena moltiplica dL/dŷ, dŷ/dz e dz/dw = x.
```

```quiz id=dl-bp-q2 type=truefalse skill=dl-backprop
? La backpropagation calcola tutti i gradienti dei parametri con un passaggio in avanti e uno all'indietro.
= true
> È questa efficienza a rendere possibile l'addestramento di grandi reti.
```

```exercise
dl-ex-backprop
```

> [!SUMMARY]
> - Backpropagation = regola della catena dalla loss all'indietro attraverso ogni strato.
> - Ogni strato contribuisce con una derivata locale; i gradienti sono prodotti di queste.
> - I gradienti che svaniscono/esplodono si domano con ReLU, inizializzazione, normalizzazione e connessioni residue.
