## Dal ciclo alla comprehension

Costruire una nuova lista a partire da una esistente è così comune che Python ha una sintassi compatta apposta. Confronta:

```python
numbers = [1, 2, 3, 4, 5, 6]

squares = []
for n in numbers:
    squares.append(n * n)
print(squares)

squares = [n * n for n in numbers]
print(squares)
```

Leggi una **list comprehension** da sinistra a destra come una frase: «*`n * n` per ogni `n` in `numbers`*». Produce una nuova lista e non cambia l'originale.

## Filtrare

Aggiungi un `if` alla fine per tenere solo alcuni elementi:

```python
numbers = [5, 12, 7, 20, 3, 18]
big = [n for n in numbers if n > 10]
doubled_odds = [n * 2 for n in numbers if n % 2 == 1]
print(big, doubled_odds)
```

La forma generale è `[espressione for elemento in iterabile if condizione]`. La condizione filtra *quali* elementi si usano; l'espressione decide *cosa* entra nella nuova lista.

```quiz id=py-comp-q1 type=predict skill=py-comprehensions
? Che cosa stampa?
~~~
words = ["sky", "ocean", "sun", "forest"]
print([w.upper() for w in words if len(w) > 3])
~~~
= ['OCEAN', 'FOREST']
> Solo le parole più lunghe di 3 caratteri passano il filtro, poi ciascuna diventa maiuscola. Stampare una lista mostra le stringhe tra apici singoli.
```

## Comprehension di set e di dizionari

La stessa idea funziona con le graffe. Una **set comprehension** elimina i duplicati; una **dict comprehension** costruisce coppie chiave/valore:

```python
emails = ["ada@x.com", "bob@y.org", "cy@x.com"]
domains = {e.split("@")[1] for e in emails}
print(sorted(domains))

prices = {"coffee": 1.2, "tea": 1.0, "juice": 2.5}
with_vat = {item: round(p * 1.22, 2) for item, p in prices.items()}
print(with_vat)

lengths = {name: len(name) for name in ["Ada", "Grace"]}
print(lengths)
```

## Espressioni generatore

Con le parentesi tonde al posto delle quadre ottieni un'**espressione generatore**: produce i valori uno alla volta invece di costruire un'intera lista. Passala direttamente a funzioni come `sum`, `max` o `any`:

```python
numbers = range(1, 1_000_001)
print(sum(n * n for n in numbers if n % 3 == 0))
print(any(n > 999_999 for n in numbers))
```

Così non si tengono mai in memoria un milione di quadrati: ognuno viene calcolato, consumato e scartato.

## Quando non usare una comprehension

Le comprehension servono a **costruire collezioni**. Se ti servono più istruzioni per elemento, effetti collaterali come stampare, o condizioni annidate che richiedono commenti, un ciclo normale è più chiaro.

> [!MISTAKE] Comprehension per gli effetti collaterali
> `[print(x) for x in items]` funziona ma costruisce un'inutile lista di `None` e nasconde l'intenzione. Usa `for x in items: print(x)`.

```quiz id=py-comp-q2 type=single skill=py-comprehensions
? Quale comprehension costruisce `{1: 1, 2: 4, 3: 9}`?
- `[n: n * n for n in range(1, 4)]`
+ `{n: n * n for n in range(1, 4)}`
- `{n * n for n in range(1, 4)}`
- `(n, n * n for n in range(1, 4))`
> Le dict comprehension usano le graffe con `chiave: valore`. Le graffe senza due punti creano un set.
```

```quiz id=py-comp-q3 type=predict skill=py-comprehensions
? Che cosa stampa?
~~~
nums = [3, 8, 2, 9]
print(sum(n for n in nums if n % 2 == 0), max(n * 2 for n in nums))
~~~
= 10 18
> I numeri pari sono 8 e 2 (somma 10); raddoppiando tutto il massimo è 18.
```

```exercise
py-ex-refactor-loop
```

> [!SUMMARY]
> - `[expr for x in items if cond]` costruisce una lista; `{…}` un set, `{k: v …}` un dizionario.
> - Le comprehension creano nuove collezioni; l'originale non cambia.
> - `(expr for x in items)` è un generatore pigro, ideale dentro `sum`, `max`, `any`, `all`.
> - Usa un ciclo normale quando ti servono più istruzioni o effetti collaterali.
