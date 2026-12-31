## Counter: contare è facile

Contare le cose è così comune che `collections.Counter` esiste solo per questo. È un dizionario che associa ogni elemento al numero di volte in cui compare:

```python
from collections import Counter

words = "the cat and the hat and the bat".split()
counts = Counter(words)
print(counts["the"], counts["dog"])
print(counts.most_common(2))

letters = Counter("mississippi")
print(letters)
```

Gli elementi mancanti contano 0 invece di sollevare `KeyError`. I Counter si possono anche sommare e sottrarre:

```python
from collections import Counter

monday = Counter(apples=3, pears=1)
tuesday = Counter(apples=1, kiwis=4)
print(monday + tuesday)
print((monday + tuesday).total())
```

## defaultdict: raggruppare senza controlli

Un `defaultdict` crea al volo un valore la prima volta che si accede a una chiave mancante. Con `list` come fabbrica, raggruppare diventa una riga per elemento:

```python
from collections import defaultdict

orders = [("Ada", "tea"), ("Bob", "coffee"), ("Ada", "cake"), ("Cy", "tea")]
by_customer = defaultdict(list)
for customer, item in orders:
    by_customer[customer].append(item)
print(dict(by_customer))

by_item = defaultdict(set)
for customer, item in orders:
    by_item[item].add(customer)
print(sorted(by_item["tea"]))
```

Senza, scriveresti `if customer not in groups: groups[customer] = []` prima di ogni append.

```quiz id=py2-coll-q1 type=predict skill=py2-stdlib
? Che cosa stampa?
~~~
from collections import Counter
c = Counter("banana")
print(c.most_common(1), c["z"])
~~~
= [('a', 3)] 0
> `'a'` compare tre volte; chiedere un elemento mancante restituisce 0.
```

## deque: una coda veloce a due estremità

Togliere dall'inizio di una lista è lento (tutti gli altri elementi si spostano). Una `deque` aggiunge e toglie a entrambe le estremità in tempo costante — perfetta per le code. Con `maxlen` tiene solo gli elementi più recenti:

```python
from collections import deque

queue = deque(["Ada", "Bob"])
queue.append("Cy")
print(queue.popleft(), list(queue))

last_three = deque(maxlen=3)
for reading in [10, 12, 11, 15, 14]:
    last_three.append(reading)
    print(round(sum(last_three) / len(last_three), 1), end=" ")
print()
```

La seconda parte è una **media mobile**: una volta piena, aggiungere una lettura scarta automaticamente la più vecchia.

## namedtuple

Una `namedtuple` è una tupla i cui campi hanno anche un nome — record leggeri che si spacchettano come tuple:

```python
from collections import namedtuple

City = namedtuple("City", "name country population")
turin = City("Turin", "Italy", 841_600)
print(turin.name, turin[2])
name, country, _ = turin
print(f"{name} is in {country}")
```

> [!TIP] namedtuple o dataclass?
> Usa `namedtuple` per piccoli record immutabili che devono comportarsi come tuple. Preferisci una `dataclass` quando ti servono default, metodi, validazione o modificabilità.

```quiz id=py2-coll-q2 type=single skill=py2-stdlib
? Devi tenere solo le 100 righe di log più recenti. Quale struttura è più adatta?
- `list` con `pop(0)`
- `Counter`
+ `deque(maxlen=100)`
- `defaultdict(list)`
> Una deque limitata scarta automaticamente l'elemento più vecchio, ed entrambe le estremità sono O(1).
```

```quiz id=py2-coll-q3 type=truefalse skill=py2-stdlib
? `defaultdict(int)` restituisce 0 per le chiavi mancanti e memorizza quella chiave.
= true
> Accedere a una chiave mancante chiama `int()` (che restituisce 0) e inserisce il risultato, ed è per questo che `d[key] += 1` funziona e basta.
```

```exercise
py2-ex-anagrams
```

> [!SUMMARY]
> - `Counter` conta gli elementi; `most_common(n)` dà i più frequenti.
> - `defaultdict(fabbrica)` crea automaticamente i valori mancanti — ottimo per raggruppare.
> - `deque` è una coda veloce; `maxlen` mantiene una finestra scorrevole.
> - `namedtuple` dà alle tuple nomi di campo leggibili.
