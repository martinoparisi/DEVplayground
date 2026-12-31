## Un neurone è una minuscola funzione

Un neurone artificiale riceve gli input `x₁…xₙ`, moltiplica ciascuno per un **peso**, aggiunge un **bias** e fa passare la somma attraverso una **funzione di attivazione**: `output = activation(w·x + b)`. Uno **strato** sono tanti neuroni che leggono gli stessi input; una **rete** impila strati, ognuno dei quali alimenta il successivo.

```python
import math

def neuron(inputs, weights, bias, activation):
    z = sum(x * w for x, w in zip(inputs, weights)) + bias
    return activation(z)

relu = lambda z: max(0.0, z)
sigmoid = lambda z: 1 / (1 + math.exp(-z))

x = [0.5, -1.0, 2.0]
print(round(neuron(x, [0.4, 0.3, 0.2], 0.1, relu), 3))
print(round(neuron(x, [0.4, 0.3, 0.2], 0.1, sigmoid), 3))
print(round(neuron(x, [-1.0, 1.0, -1.0], 0.0, relu), 3))
```

## Perché le attivazioni devono essere non lineari

Senza un'attivazione non lineare, impilare strati è inutile: una funzione lineare di una funzione lineare è ancora lineare, quindi una rete di 100 strati equivarrebbe a un solo strato. Le non linearità permettono alle reti di modellare curve, interazioni e confini di decisione di qualsiasi forma.

| Attivazione | Formula | Uso tipico |
|------------|---------|-------------|
| ReLU | max(0, z) | strati nascosti (predefinita) |
| sigmoide | 1 / (1 + e^−z) | probabilità di una classe |
| tanh | (e^z − e^−z) / (e^z + e^−z) | strati nascosti, centrata in 0 |
| softmax | e^zᵢ / Σ e^zⱼ | probabilità su molte classi |

## Dai punteggi alle probabilità

L'ultimo strato di un classificatore restituisce un **logit** (punteggio) per classe. La **softmax** li trasforma in probabilità che sommano a 1, e la **cross-entropy** misura quanta probabilità è andata alla classe corretta:

```python
import math

def softmax(logits):
    biggest = max(logits)                       # subtract the max for numerical stability
    exps = [math.exp(z - biggest) for z in logits]
    total = sum(exps)
    return [e / total for e in exps]

def cross_entropy(logits, target):
    return -math.log(softmax(logits)[target])

logits = [2.0, 1.0, 0.1]                        # cat, dog, bird
probs = softmax(logits)
print([round(p, 3) for p in probs], round(sum(probs), 6))
print("loss if it's a cat:", round(cross_entropy(logits, 0), 3))
print("loss if it's a bird:", round(cross_entropy(logits, 2), 3))
```

Le previsioni corrette e sicure danno una loss piccola; quelle sbagliate e sicure una loss grande — esattamente il segnale di cui ha bisogno l'addestramento.

```quiz id=dl-neuron-q1 type=single skill=dl-neurons
? Perché le reti hanno bisogno di funzioni di attivazione non lineari?
+ Senza, qualsiasi pila di strati si riduce a un'unica funzione lineare
- Rendono l'addestramento più veloce sulle GPU
- Mantengono positivi i pesi
- Normalizzano gli input
> La composizione di mappe lineari è lineare; la non linearità dà potere alla profondità.
```

```quiz id=dl-neuron-q2 type=predict skill=dl-neurons lang=python
? Che cosa stampa?
~~~
relu = lambda z: max(0, z)
weights, bias = [2, -1], -1
for x in ([1, 1], [2, 0], [0, 3]):
    print(relu(sum(a * b for a, b in zip(x, weights)) + bias), end=" ")
print()
~~~
= 0 3 0
> I valori di z sono 0, 3 e −4; ReLU porta a 0 quello negativo.
```

```exercise
dl-ex-perceptron
```

> [!SUMMARY]
> - Neurone = attivazione(pesi · input + bias); gli strati impilano i neuroni.
> - Le attivazioni non lineari (ReLU, tanh, sigmoide) rendono utile la profondità.
> - La softmax converte i logit in probabilità; la cross-entropy le valuta rispetto alla classe vera.
