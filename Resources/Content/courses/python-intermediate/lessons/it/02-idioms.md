## Spacchettamento

Python può assegnare più nomi in una volta da qualsiasi iterabile. È così che le funzioni «restituiscono più valori» ed è così che si scambiano le variabili:

```python
point = (3, 4)
x, y = point
print(x, y)

x, y = y, x
print(x, y)

name, (lat, lon) = "Turin", (45.07, 7.69)
print(name, lat, lon)
```

Un nome con l'asterisco raccoglie «tutto il resto» in una lista:

```python
first, *middle, last = [10, 20, 30, 40, 50]
print(first, middle, last)

head, *tail = "abc"
print(head, tail)
```

Il numero di nomi deve corrispondere, altrimenti Python solleva `ValueError: too many values to unpack`.

## enumerate e zip

Invece di usare gli indici con `range(len(...))`, chiedi ciò che ti serve davvero:

```python
names = ["Ada", "Grace", "Linus"]
scores = [92, 88, 75]

for position, name in enumerate(names, start=1):
    print(position, name)

for name, score in zip(names, scores):
    print(f"{name}: {score}")

print(dict(zip(names, scores)))
```

`zip` si ferma all'input più corto. Passa `strict=True` quando gli input *devono* avere la stessa lunghezza — in quel caso una differenza solleva un errore invece di scartare dati in silenzio.

```quiz id=py2-idioms-q1 type=predict skill=py2-idioms
? Che cosa stampa?
~~~
letters = "abcd"
numbers = [1, 2, 3]
print(list(zip(letters, numbers)))
~~~
= [('a', 1), ('b', 2), ('c', 3)]
> `zip` accoppia gli elementi posizione per posizione e si ferma quando finisce l'input più corto (la lista di tre numeri).
```

## Ordinare con le funzioni chiave

`sorted()` restituisce una nuova lista ordinata; `list.sort()` ordina sul posto. Entrambi accettano una funzione `key` che trasforma ogni elemento nel valore da confrontare:

```python
words = ["banana", "Kiwi", "apple", "fig"]
print(sorted(words))
print(sorted(words, key=str.lower))
print(sorted(words, key=len, reverse=True))

people = [("Ada", 36), ("Grace", 85), ("Linus", 28)]
print(sorted(people, key=lambda person: person[1]))
```

Una **lambda** è una minuscola funzione anonima: `lambda person: person[1]` equivale a una `def` che restituisce `person[1]`. Per ordinare secondo più criteri, restituisci una tupla — le tuple si confrontano elemento per elemento:

```python
students = [("Ada", 3, 92), ("Bob", 2, 92), ("Cy", 3, 75)]
by_score_then_name = sorted(students, key=lambda s: (-s[2], s[0]))
print(by_score_then_name)
```

Il segno meno ordina i punteggi dal più alto al più basso mentre i nomi restano in ordine alfabetico.

> [!MISTAKE] `sorted` contro `.sort()`
> `result = items.sort()` imposta `result` a `None`: `.sort()` modifica la lista e non restituisce nulla. Usa `sorted(items)` quando ti serve la copia ordinata.

## any, all, min e max con key

```python
temps = [18.5, 22.1, 30.4, 25.0]
print(any(t > 30 for t in temps), all(t > 10 for t in temps))

cities = {"Turin": 0.85, "Rome": 2.75, "Milan": 1.35}
print(max(cities, key=cities.get))
print(min(cities.items(), key=lambda item: item[1]))
```

```quiz id=py2-idioms-q2 type=predict skill=py2-idioms
? Che cosa stampa?
~~~
first, *rest = sorted([5, 1, 4], reverse=True)
print(first, rest)
~~~
= 5 [4, 1]
> La lista viene ordinata dal più alto al più basso, poi spacchettata: `first` prende 5 e `rest` raccoglie gli altri due elementi in una lista.
```

```quiz id=py2-idioms-q3 type=single skill=py2-idioms
? Quale espressione dà la parola più lunga di `words`?
- `max(words)`
+ `max(words, key=len)`
- `sorted(words)[-1]`
- `len(max(words))`
> Senza `key`, le stringhe si confrontano in ordine alfabetico. `key=len` confronta per lunghezza.
```

```exercise
py2-ex-leaderboard
```

> [!SUMMARY]
> - Lo spacchettamento assegna più nomi in una volta; `*rest` raccoglie il resto.
> - `enumerate` dà le posizioni, `zip` percorre insieme più sequenze.
> - `key=` personalizza `sorted`, `min`, `max`; restituisci una tupla per ordinare secondo più criteri.
> - `any` e `all` con un'espressione generatore rispondono a domande sì/no su una collezione.
