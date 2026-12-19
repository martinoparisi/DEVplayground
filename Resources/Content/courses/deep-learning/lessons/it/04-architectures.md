## Reti convoluzionali (visione)

Le immagini hanno una struttura: i pixel vicini sono collegati, e un gatto è un gatto ovunque compaia. Una **convoluzione** fa scorrere un piccolo filtro (per esempio 3×3) sull'immagine, calcolando una somma pesata in ogni posizione — rilevando lo stesso schema (un bordo, una texture) ovunque con pochissimi pesi. Impilare convoluzioni e **pooling** costruisce feature che vanno dai bordi alle forme agli oggetti.

La dimensione dell'output di una convoluzione lungo una dimensione è `floor((input + 2·padding − kernel) / stride) + 1`:

```python runtime=python-torch
import torch
from torch import nn

image_batch = torch.zeros(8, 3, 32, 32)                 # 8 RGB images of 32×32
conv = nn.Conv2d(in_channels=3, out_channels=16, kernel_size=3, padding=1)
pool = nn.MaxPool2d(2)
features = pool(torch.relu(conv(image_batch)))
print(features.shape)                                    # padding=1 keeps 32×32, pooling halves it
print(sum(p.numel() for p in conv.parameters()), "weights in the conv layer")
print(nn.Conv2d(3, 8, kernel_size=5, stride=2)(image_batch).shape)
```

## Reti ricorrenti (sequenze)

Testo, audio e serie temporali sono sequenze. Una rete **ricorrente** legge un elemento alla volta e porta avanti uno **stato** nascosto, così ogni output può dipendere da tutto ciò che è stato visto finora. LSTM e GRU aggiungono dei gate per ricordare informazioni su intervalli più lunghi. Il loro punto debole: l'elaborazione è sequenziale (lenta) e le dipendenze a lunghissimo raggio restano difficili.

## Attention e Transformer (linguaggio e oltre)

L'**attention** permette a ogni elemento di una sequenza di guardare direttamente ogni altro elemento e decidere quanto usarlo. Ogni token produce una **query**, una **key** e un **value**; i pesi sono `softmax(Q·Kᵀ / √d)` e l'output è la somma pesata dei value. I **Transformer** impilano strati di attention (con strati feed-forward e connessioni residue) e fanno funzionare i grandi modelli linguistici di oggi, i modelli per le immagini e altro ancora.

```python runtime=python-torch
import torch

torch.manual_seed(0)
tokens, d = 4, 8
x = torch.randn(tokens, d)                       # 4 token embeddings
Wq, Wk, Wv = (torch.randn(d, d) * 0.3 for _ in range(3))
Q, K, V = x @ Wq, x @ Wk, x @ Wv
weights = torch.softmax(Q @ K.T / d ** 0.5, dim=-1)
output = weights @ V
print(weights.shape, output.shape)
print("each row of weights sums to 1:", torch.allclose(weights.sum(dim=-1), torch.ones(tokens)))
```

Poiché tutti i token vengono elaborati in parallelo, i Transformer si addestrano in modo efficiente sulle GPU — al prezzo di un'attention quadratica rispetto alla lunghezza della sequenza.

```quiz id=dl-arch-q1 type=single skill=dl-architectures
? Un'immagine 28×28 passa per una convoluzione con kernel 5, stride 1, senza padding. Quanto è larga l'uscita?
+ 24
- 28
- 23
- 14
> (28 + 0 − 5) / 1 + 1 = 24.
```

```quiz id=dl-arch-q2 type=multiple skill=dl-architectures
? Quali affermazioni sull'attention sono vere?
+ Ogni output è una media pesata dei vettori value
+ I pesi vengono dal confronto delle query con le key
+ Tutte le posizioni si possono calcolare in parallelo
- Richiede di elaborare i token uno dopo l'altro come una RNN
> Il parallelismo sulle posizioni è un vantaggio chiave rispetto alle RNN.
```

```exercise
dl-ex-attention
```

> [!SUMMARY]
> - Le CNN condividono piccoli filtri sulle immagini; dimensione dell'output = ⌊(n + 2p − k)/s⌋ + 1.
> - Le RNN portano uno stato nascosto lungo le sequenze; LSTM/GRU regolano la memoria con i gate.
> - Attention = softmax(QKᵀ/√d)·V; i Transformer la impilano e dominano l'IA moderna.
