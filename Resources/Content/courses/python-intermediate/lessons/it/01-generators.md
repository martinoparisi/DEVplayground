## Che cosa fa davvero un ciclo for

Ogni ciclo `for` in Python segue lo stesso protocollo. Chiede all'oggetto un **iteratore** con `iter()`, poi chiama `next()` su di esso finché un'eccezione `StopIteration` non dice che non è rimasto nulla:

```python
colors = ["red", "green", "blue"]
it = iter(colors)
print(next(it))
print(next(it))
print(next(it))
try:
    next(it)
except StopIteration:
    print("done")
```

Liste, stringhe, dizionari, file e range sono **iterabili**: possono fornire iteratori. Un iteratore ricorda *dove si trova*, ed è per questo che si può percorrere una sola volta:

```python
it = iter([1, 2, 3])
print(list(it))
print(list(it))
```

Il secondo `list(it)` è vuoto: l'iteratore è esaurito.

> [!DEFINITION] Iterabile contro iteratore
> Un **iterabile** può produrre un iteratore (`iter(x)` funziona). Un **iteratore** produce valori uno alla volta con `next()` ed è a sua volta iterabile. Una lista è iterabile ma non è un iteratore.

## Funzioni generatore

Scrivere a mano una classe iteratore è noioso. Una **funzione generatore** lo fa per te: qualsiasi funzione che contiene `yield` restituisce un generatore, e il suo corpo viene eseguito in modo pigro — fino al `yield` successivo ogni volta che viene chiesto un valore.

```python
def countdown(n):
    print("starting")
    while n > 0:
        yield n
        n -= 1
    print("finished")

gen = countdown(3)
print("created")
for value in gen:
    print(value)
```

Nota che `"starting"` viene stampato solo quando il ciclo chiede il primo valore, *dopo* `"created"`. Tra due valori la funzione è in pausa, con tutte le sue variabili locali intatte.

```quiz id=py2-gen-q1 type=predict skill=py2-iteration
? Che cosa stampa?
~~~
def evens(limit):
    for n in range(limit):
        if n % 2 == 0:
            yield n

g = evens(7)
print(next(g), next(g), list(g))
~~~
= 0 2 [4, 6]
> Le prime due chiamate a `next` prendono 0 e 2; `list(g)` raccoglie ciò che resta dello stesso generatore.
```

## Pipeline pigre

I generatori si compongono. Ogni passo prende un elemento dal passo precedente, quindi una pipeline su un input enorme (o infinito!) non usa quasi memoria:

```python
def numbers():
    n = 1
    while True:          # infinite — fine, because it's lazy
        yield n
        n += 1

def squares(items):
    for x in items:
        yield x * x

def take(items, count):
    for i, x in enumerate(items):
        if i == count:
            return
        yield x

print(list(take(squares(numbers()), 5)))
```

La libreria standard ha già molti di questi mattoncini in `itertools`:

```python
from itertools import count, islice, chain

print(list(islice(count(10, 5), 4)))
print(list(chain("ab", [1, 2])))
```

> [!TIP] Espressioni generatore
> `(x * x for x in items)` è un generatore in una riga. Usalo direttamente dentro `sum`, `max`, `any`, `"".join(...)`: `sum(len(w) for w in words)`.

```quiz id=py2-gen-q2 type=truefalse skill=py2-iteration
? Chiamare una funzione generatore esegue subito il suo corpo fino al primo `yield`.
= false
> Chiamarla crea solo l'oggetto generatore. Il corpo inizia a essere eseguito al primo `next()` (o alla prima iterazione di un ciclo).
```

```quiz id=py2-gen-q3 type=single skill=py2-iteration
? Perché non puoi ciclare due volte sullo stesso generatore?
- I generatori vengono cancellati dopo il primo ciclo
+ Un generatore è un iteratore: una volta esaurito non ha più valori
- I cicli `for` chiudono ogni oggetto che usano
- I generatori si possono usare solo con `next()`
> Come ogni iteratore, un generatore ricorda la sua posizione. Per ciclare di nuovo, chiama di nuovo la funzione generatore per averne uno nuovo.
```

```exercise
py2-ex-chunks
```

> [!SUMMARY]
> - `for` usa `iter()` e `next()` fino a `StopIteration`.
> - Una funzione con `yield` restituisce un generatore pigro che si mette in pausa tra un valore e l'altro.
> - I generatori si concatenano in pipeline che risparmiano memoria; `itertools` ha pezzi già pronti.
> - Gli iteratori si usano una sola volta: creane uno nuovo per iterare di nuovo.
