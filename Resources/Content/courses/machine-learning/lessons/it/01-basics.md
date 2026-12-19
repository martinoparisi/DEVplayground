## Imparare una funzione dagli esempi

Nell'**apprendimento supervisionato** hai degli esempi di cui si conosce la risposta giusta: ogni esempio ha delle **feature** (gli input, per esempio lunghezza e larghezza dei petali di un fiore) e un'**etichetta** (l'output, per esempio la sua specie). Un algoritmo di apprendimento costruisce da questi esempi un **modello** che prevede le etichette per input nuovi.

- **Classificazione**: l'etichetta è una categoria (spam / non spam, specie).
- **Regressione**: l'etichetta è un numero (prezzo di una casa, temperatura).

## Addestramento e test

Un modello che memorizza i suoi esempi di addestramento può sembrare perfetto ed essere inutile sui dati nuovi. Per questo teniamo da parte una porzione dei dati come **test set**, addestriamo sul resto e misuriamo solo sul test set:

```python
import random

random.seed(7)
data = [(x, "big" if x > 50 else "small") for x in random.sample(range(100), 20)]
random.shuffle(data)
split = int(len(data) * 0.75)
train, test = data[:split], data[split:]
print(len(train), "training examples,", len(test), "test examples")
print("first training example:", train[0])
```

## k-nearest neighbours

Il classificatore più semplice: per etichettare un nuovo punto, trova i **k** esempi di addestramento più vicini e fai un voto a maggioranza. Nessuna fase di addestramento — il modello *sono* i dati.

```python
import math
from collections import Counter

# (petal length, petal width) → species
train = [((1.4, 0.2), "setosa"), ((1.3, 0.2), "setosa"), ((1.5, 0.3), "setosa"),
         ((4.5, 1.5), "versicolor"), ((4.1, 1.3), "versicolor"), ((4.7, 1.4), "versicolor"),
         ((6.0, 2.5), "virginica"), ((5.8, 2.2), "virginica"), ((5.1, 1.9), "virginica")]

def distance(a, b):
    return math.dist(a, b)              # Euclidean distance

def knn_predict(point, k=3):
    nearest = sorted(train, key=lambda example: distance(point, example[0]))[:k]
    votes = Counter(label for _, label in nearest)
    return votes.most_common(1)[0][0]

for flower in [(1.6, 0.4), (4.4, 1.4), (5.5, 2.0), (4.9, 1.7)]:
    print(flower, "→", knn_predict(flower))
```

kNN mostra le idee di base: una nozione di **somiglianza**, un iperparametro (`k`) che scegli tu, e previsioni basate sui dati. I suoi punti deboli: è lento con milioni di esempi, ed è sensibile alla **scala** delle feature — se una feature è in centimetri e un'altra in chilometri, le distanze sono dominate dalla prima. Per questo di solito le feature vengono normalizzate.

```quiz id=ml-basics-q1 type=single skill=ml-basics
? Prevedere la temperatura di domani in °C è…
+ un problema di regressione
- un problema di classificazione
- apprendimento non supervisionato
- non è un problema di machine learning
> L'etichetta è un numero continuo.
```

```quiz id=ml-basics-q2 type=truefalse skill=ml-basics
? Misurare l'accuratezza sugli esempi di addestramento dà una stima affidabile di come andrà un modello sui dati nuovi.
= false
> I modelli possono memorizzare i dati di addestramento; solo i dati mai visti (di test) danno una stima onesta.
```

```exercise
ml-ex-knn
```

> [!SUMMARY]
> - L'apprendimento supervisionato associa feature ed etichette usando esempi etichettati.
> - Valuta sempre su dati tenuti fuori dall'addestramento.
> - kNN prevede con un voto a maggioranza tra i k punti di addestramento più vicini; prima scala le feature.
