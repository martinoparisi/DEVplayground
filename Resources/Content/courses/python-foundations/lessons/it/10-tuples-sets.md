## Tuple: gruppi fissi di valori

Una **tupla** è come una lista che non si può cambiare dopo averla creata. Si scrive con le parentesi tonde (o solo con le virgole):

```python
point = (3, 4)
rgb = 255, 128, 0
print(point[0], len(rgb))
```

Usa una tupla quando il numero e il significato delle parti sono fissi — una coordinata `(x, y)`, una data `(2026, 11, 22)`, un colore RGB. L'immutabilità è un vantaggio: nessuno può aggiungere per sbaglio una terza coordinata.

```python error
point = (3, 4)
point[0] = 10
```

`TypeError: 'tuple' object does not support item assignment`.

## Spacchettamento

Le tuple danno il meglio con lo **spacchettamento**: assegnare ogni parte a un nome. Le funzioni lo usano per restituire più valori insieme:

```python
def min_max(values):
    return min(values), max(values)

low, high = min_max([7, 2, 9, 4])
print(f"range {low}–{high}")

for name, score in [("Ada", 92), ("Linus", 78)]:
    print(name, score)
```

Una funzione che «restituisce due valori» in realtà restituisce una tupla, che chi chiama spacchetta.

```quiz id=py-tup-q1 type=predict skill=py-collections
? Che cosa stampa?
~~~
def stats(a, b):
    return a + b, a * b

s, p = stats(3, 5)
both = stats(2, 2)
print(s, p, both)
~~~
= 8 15 (4, 4)
> Lo spacchettamento divide la tupla in due nomi; senza spacchettare ottieni la tupla stessa.
```

## Set: valori unici

Un **set** è una collezione non ordinata **senza duplicati**. Lo crei con le graffe o con `set()`:

```python
tags = {"python", "sql", "python", "git"}
print(len(tags))
visitors = ["ada", "bob", "ada", "cy", "bob"]
unique = set(visitors)
print(len(unique), "unique visitors")
```

> [!WARNING] `{}` non è un set vuoto
> `{}` crea un **dizionario** vuoto. Usa `set()` per un set vuoto.

Poiché i set non hanno ordine, non puoi indicizzarli (`tags[0]` è un errore), e stamparli può mostrare gli elementi in qualsiasi ordine. Ordinali quando ti serve un ordine stabile: `sorted(tags)`.

## Appartenenza veloce e operazioni sugli insiemi

Controllare `x in some_set` è velocissimo anche con milioni di elementi, perché i set usano l'hashing. Le liste devono scorrere un elemento alla volta. I set supportano anche le operazioni matematiche:

```python
python_devs = {"ada", "bob", "cy"}
sql_devs = {"bob", "dee"}
print(sorted(python_devs | sql_devs))   # union: in either
print(sorted(python_devs & sql_devs))   # intersection: in both
print(sorted(python_devs - sql_devs))   # difference: only in the first
print("dee" in sql_devs)
```

> [!PRACTICE] Usi tipici
> Rimuovere duplicati, «quali clienti hanno comprato entrambi i prodotti?», «quali campi obbligatori mancano?» (`required - provided`), e controlli rapidi del tipo «l'ho già visto?» dentro i cicli.

```quiz id=py-tup-q2 type=single skill=py-collections
? Memorizzi una data come anno, mese, giorno e vuoi evitare modifiche accidentali. Quale tipo è più adatto?
+ Una tupla `(2026, 11, 22)`
- Una lista `[2026, 11, 22]`
- Un set `{2026, 11, 22}`
> Una tupla ha una struttura fissa e non si può modificare. Un set perderebbe l'ordine (e unirebbe i valori uguali).
```

```quiz id=py-tup-q3 type=predict skill=py-collections
? Che cosa stampa?
~~~
a = {1, 2, 3, 4}
b = {3, 4, 5}
print(len(a | b), sorted(a & b), sorted(b - a))
~~~
= 5 [3, 4] [5]
> L'unione contiene 1–5 (cinque valori), l'intersezione è {3, 4}, e solo il 5 è in `b` ma non in `a`.
```

```quiz id=py-tup-q4 type=truefalse skill=py-collections
? `len(set([1, 1, 2, 2, 3]))` vale 5.
= false
> Convertire in set rimuove i duplicati, lasciando {1, 2, 3}: lunghezza 3.
```

```exercise
py-ex-unique-words
```

> [!SUMMARY]
> - Le tuple sono sequenze immutabili per gruppi fissi; spacchettale con `a, b = pair`.
> - Le funzioni restituiscono più valori come una tupla.
> - I set memorizzano valori unici e non ordinati; `set()` è il set vuoto.
> - Usa `in` con i set per ricerche veloci e `| & -` per unione, intersezione e differenza.
