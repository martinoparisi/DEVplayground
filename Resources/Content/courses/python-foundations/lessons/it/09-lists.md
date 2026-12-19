## Tanti valori in un unico posto

Una **lista** memorizza una sequenza ordinata di valori. Si scrive con parentesi quadre e virgole:

```python
temperatures = [18.5, 21.0, 19.2, 23.8]
names = ["Ada", "Grace", "Linus"]
mixed = [1, "two", 3.0, True]
empty = []
print(len(temperatures), names, empty)
```

`len()` restituisce il numero di elementi. Le liste possono contenere qualsiasi tipo, ma in pratica di solito contengono elementi dello stesso genere.

## Indici e slice

Ogni elemento ha una posizione, il suo **indice**, che parte da **0**. Gli indici negativi contano dalla fine: `-1` è l'ultimo elemento.

```python
letters = ["a", "b", "c", "d", "e"]
print(letters[0], letters[2], letters[-1])
print(letters[1:4])
print(letters[:2], letters[3:])
print(letters[::2])
```

Una **slice** `list[start:stop]` restituisce una nuova lista da `start` fino a `stop` **escluso**. I limiti omessi significano «dall'inizio» o «fino alla fine», e un terzo numero è il passo.

Accedere a un indice che non esiste solleva `IndexError` — un classico sintomo di errore di uno («off-by-one»):

```python error
letters = ["a", "b", "c"]
print(letters[3])
```

```quiz id=py-list-q1 type=predict skill=py-collections
? Che cosa stampa?
~~~
nums = [10, 20, 30, 40, 50]
print(nums[1], nums[-2], nums[1:3])
~~~
= 20 40 [20, 30]
> L'indice 1 è il secondo elemento; -2 è il penultimo; la slice si ferma prima dell'indice 3.
```

## Modificare le liste

Le liste sono **mutabili**: puoi cambiarle sul posto.

```python
cart = ["bread", "milk"]
cart.append("eggs")         # add at the end
cart.insert(0, "coffee")    # add at a position
cart[1] = "sourdough"       # replace an item
removed = cart.pop()        # remove and return the last item
cart.remove("milk")         # remove the first matching value
print(cart, removed)
print("coffee" in cart, "tea" in cart)
```

`in` verifica l'appartenenza. Per elaborare ogni elemento, cicla direttamente sulla lista; usa `enumerate` quando ti serve anche l'indice:

```python
tasks = ["write", "test", "ship"]
for position, task in enumerate(tasks, start=1):
    print(position, task)
```

## Ordinare

`sorted(list)` restituisce una **nuova** lista ordinata; `list.sort()` ordina **sul posto** e restituisce `None`. Entrambe accettano `reverse=True` e una funzione `key`:

```python
scores = [72, 95, 58, 88]
print(sorted(scores))
print(scores)
scores.sort(reverse=True)
print(scores)
words = ["pear", "Fig", "apple"]
print(sorted(words, key=str.lower))
```

> [!MISTAKE] `x = x.sort()`
> `sort()` modifica la lista e restituisce `None`, quindi assegnare il suo risultato sostituisce la tua lista con `None`. Usa `x.sort()` da solo oppure `x = sorted(x)`.

## Alias: due nomi, una lista

L'assegnazione non copia mai una lista: crea un secondo nome per la **stessa** lista. Le modifiche fatte con un nome si vedono anche con l'altro:

```python
original = [1, 2, 3]
alias = original
alias.append(4)
print(original)

copy = original.copy()   # or original[:]
copy.append(5)
print(original, copy)
```

```quiz id=py-list-q2 type=predict skill=py-collections
? Che cosa stampa?
~~~
a = [1, 2]
b = a
b += [3]
c = a[:]
c.append(4)
print(a, len(c))
~~~
= [1, 2, 3] 4
> `b` è la stessa lista di `a`, quindi `+=` cambia entrambe. `c` è una copia, quindi aggiungere a lei non tocca `a`; `c` ha 4 elementi.
```

## Funzioni predefinite utili

`sum`, `min`, `max` funzionano sulle liste di numeri; combinale per statistiche veloci:

```python
grades = [7, 9, 6, 10, 8]
print(sum(grades) / len(grades), min(grades), max(grades))
```

```quiz id=py-list-q3 type=single skill=py-collections
? `items = ["x", "y", "z"]`. Quale espressione dà `["y", "z"]`?
- `items[1:2]`
+ `items[1:]`
- `items[-1:]`
- `items[2:]`
> `items[1:]` parte dall'indice 1 e arriva fino alla fine.
```

```exercise
py-ex-list-stats
```

> [!SUMMARY]
> - Le liste sono sequenze ordinate e mutabili: `[a, b, c]`, indicizzate da 0, `-1` è l'ultimo elemento.
> - Le slice `lst[start:stop:step]` restituiscono nuove liste ed escludono `stop`.
> - `append`, `insert`, `pop`, `remove`, `in`, `enumerate` coprono gran parte del lavoro quotidiano.
> - `sorted()` restituisce una nuova lista; `.sort()` ordina sul posto e restituisce `None`.
> - `b = a` condivide una sola lista; copia con `a.copy()` o `a[:]`.
