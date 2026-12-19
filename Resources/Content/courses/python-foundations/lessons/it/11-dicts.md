## Cercare per chiave

Le liste trovano gli elementi per posizione. Spesso invece vuoi trovarli per **nome**: il prezzo del «coffee», il numero di telefono di «Ada», il punteggio del giocatore 7. Un **dizionario** (`dict`) associa **chiavi** a **valori**:

```python
prices = {"coffee": 1.20, "croissant": 1.50, "juice": 2.80}
print(prices["coffee"])
prices["tea"] = 1.10          # add a new key
prices["coffee"] = 1.30       # update an existing key
del prices["juice"]           # remove a key
print(prices)
print(len(prices), "items")
```

Le chiavi devono essere **uniche** e **hashable** (stringhe, numeri e tuple lo sono; le liste no). I valori possono essere qualsiasi cosa, comprese liste e altri dizionari. Da Python 3.7 i dizionari mantengono le chiavi nell'ordine di inserimento.

## Chiavi mancanti

Leggere una chiave che non esiste solleva `KeyError`:

```python error
stock = {"apples": 3}
print(stock["pears"])
```

Controlla prima con `in`, oppure usa `.get(key, default)`, che restituisce il valore predefinito invece di fallire:

```python
stock = {"apples": 3}
print("pears" in stock)
print(stock.get("pears", 0))
print(stock.get("apples", 0))
```

```quiz id=py-dict-q1 type=predict skill=py-dicts
? Che cosa stampa?
~~~
ages = {"ada": 36, "linus": 21}
ages["ada"] += 1
ages["grace"] = 85
print(len(ages), ages.get("bob"), ages["ada"])
~~~
= 3 None 37
> `+=` aggiorna una chiave esistente, assegnare una chiave nuova la aggiunge, e `.get` senza predefinito restituisce `None` per una chiave mancante.
```

## Iterare

Ciclare su un dizionario dà le sue **chiavi**. Usa `.values()` per i valori e `.items()` per le coppie chiave/valore, che puoi spacchettare:

```python
scores = {"Ada": 92, "Grace": 88, "Linus": 79}
for name in scores:
    print(name, end=" ")
print()
print(sum(scores.values()) / len(scores))
for name, score in scores.items():
    print(f"{name:<6} {score}")
```

## Lo schema del conteggio

Contare quante volte compaiono le cose è uno degli usi più comuni di un dizionario:

```python
text = "the cat and the hat and the bat"
counts = {}
for word in text.split():
    counts[word] = counts.get(word, 0) + 1
print(counts)

best = max(counts, key=counts.get)
print("Most common:", best, counts[best])
```

`counts.get(word, 0) + 1` legge il conteggio attuale (o 0 la prima volta) e lo memorizza aumentato di uno. `max(counts, key=counts.get)` trova la chiave con il valore più alto.

> [!TIP] Batterie incluse
> La libreria standard ha `collections.Counter`, che fa esattamente questo: `Counter(text.split()).most_common(1)`. Scrivere prima il ciclo da te ti insegna cosa fa.

## Dati annidati

I dati reali di solito sono un misto di dizionari e liste — esattamente la forma del JSON che riceverai dalle API web:

```python
user = {
    "name": "Ada",
    "languages": ["python", "sql"],
    "address": {"city": "London", "zip": "N1"},
}
print(user["address"]["city"])
print(len(user["languages"]))
user["languages"].append("git")
print(user["languages"])
```

```quiz id=py-dict-q2 type=single skill=py-dicts
? A che cosa lega `x` il ciclo `for x in {"a": 1, "b": 2}:`?
+ Alle chiavi `"a"` e `"b"`
- Ai valori `1` e `2`
- A coppie come `("a", 1)`
> Iterare un dizionario produce le chiavi. Usa `.items()` per le coppie e `.values()` per i valori.
```

```quiz id=py-dict-q3 type=multiple skill=py-dicts
? Quali possono essere chiavi di un dizionario? Seleziona tutte le risposte corrette.
+ `"email"`
+ `42`
+ `(3, 4)`
- `[3, 4]`
> Le chiavi devono essere hashable (immutabili). Le liste possono cambiare, quindi non possono essere chiavi; le tuple di valori immutabili sì.
```

```exercise
py-ex-word-count
```

> [!SUMMARY]
> - Un dict associa chiavi uniche e hashable a valori: `d[key]`, `d[key] = value`, `del d[key]`.
> - Le chiavi mancanti sollevano `KeyError`; usa `in` o `.get(key, default)`.
> - Cicla con `.keys()`, `.values()`, `.items()`.
> - `d[k] = d.get(k, 0) + 1` è lo schema del conteggio.
