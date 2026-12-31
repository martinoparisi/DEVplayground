## Meno codice ripetitivo per i dati

Molte classi esistono soprattutto per contenere dati. Scrivere a mano per loro `__init__`, `__repr__` e `__eq__` è ripetitivo. Il decoratore `@dataclass` genera tutti e tre a partire dai campi annotati:

```python
from dataclasses import dataclass

@dataclass
class Book:
    title: str
    author: str
    pages: int = 0

b = Book("Dune", "Frank Herbert", 412)
print(b)
print(b == Book("Dune", "Frank Herbert", 412))
b.pages += 1
print(b.pages)
```

I campi con un default devono venire dopo quelli senza — esattamente come i parametri delle funzioni.

## Default modificabili: field(default_factory=…)

La trappola del default modificabile vale anche qui, e le dataclass ti proteggono: `tags: list[str] = []` solleva un errore. Usa `field(default_factory=list)` per creare una nuova lista per ogni istanza:

```python
from dataclasses import dataclass, field

@dataclass
class Playlist:
    name: str
    songs: list[str] = field(default_factory=list)

a = Playlist("Focus")
b = Playlist("Run")
a.songs.append("Clair de lune")
print(a.songs, b.songs)
```

## Frozen e ordinate

`frozen=True` rende le istanze di sola lettura — e quindi hashable, così possono essere chiavi di dizionario o elementi di un set. `order=True` aggiunge `<`, `>` e compagnia, confrontando i campi in ordine:

```python
from dataclasses import dataclass

@dataclass(frozen=True, order=True)
class Version:
    major: int
    minor: int
    patch: int = 0

versions = [Version(1, 10), Version(1, 2, 5), Version(0, 9)]
print(sorted(versions)[-1])
print(Version(1, 2) in {Version(1, 2, 0)})
try:
    versions[0].major = 2
except Exception as err:
    print(type(err).__name__)
```

```quiz id=py2-dc-q1 type=predict skill=py2-dataclasses
? Che cosa stampa?
~~~
from dataclasses import dataclass

@dataclass(order=True)
class Card:
    rank: int
    suit: str

print(max([Card(10, "♠"), Card(12, "♥"), Card(12, "♣")]))
~~~
= Card(rank=12, suit='♥')
> I campi vengono confrontati in ordine: prima rank, poi suit. I due 12 sono pari sul rank, e '♥' viene dopo '♣' (code point più alto), quindi è il massimo.
```

## Validazione in __post_init__

L'`__init__` generato chiama `__post_init__` (se lo definisci) dopo aver impostato i campi — il posto giusto per validare o ricavare valori:

```python
from dataclasses import dataclass, field

@dataclass
class Temperature:
    celsius: float
    fahrenheit: float = field(init=False)

    def __post_init__(self):
        if self.celsius < -273.15:
            raise ValueError("below absolute zero")
        self.fahrenheit = self.celsius * 9 / 5 + 32

print(Temperature(25))
try:
    Temperature(-300)
except ValueError as err:
    print("error:", err)
```

`field(init=False)` tiene `fahrenheit` fuori dal costruttore perché viene calcolato.

```quiz id=py2-dc-q2 type=truefalse skill=py2-dataclasses
? Una `@dataclass` semplice (non frozen) si può usare come chiave di un dizionario.
= false
> Una dataclass normale definisce `__eq__` e imposta `__hash__` a `None`, perché i suoi campi possono cambiare. `frozen=True` (o `unsafe_hash=True`) la rende hashable.
```

```quiz id=py2-dc-q3 type=single skill=py2-dataclasses
? Come dai a ogni istanza il proprio dizionario vuoto in un campo di una dataclass?
- `data: dict = {}`
- `data: dict = dict`
+ `data: dict = field(default_factory=dict)`
- `data: dict = None`
> `default_factory` viene chiamata per ogni nuova istanza. Un `{}` letterale sarebbe condiviso, quindi le dataclass lo rifiutano.
```

```exercise
py2-ex-money
```

> [!SUMMARY]
> - `@dataclass` scrive `__init__`, `__repr__` ed `__eq__` a partire dai campi annotati.
> - Usa `field(default_factory=list)` per i default modificabili.
> - `frozen=True` rende le istanze immutabili e hashable; `order=True` aggiunge i confronti.
> - `__post_init__` valida e calcola i campi derivati.
