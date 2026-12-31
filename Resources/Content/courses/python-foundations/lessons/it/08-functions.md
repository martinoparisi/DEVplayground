## Dare un nome a un pezzo di logica

Una **funzione** racchiude alcune righe di codice sotto un nome, così puoi eseguirle quando serve, con input diversi. Hai già usato funzioni predefinite (`print`, `len`, `int`); ora scriverai le tue.

```python
def greet(name):
    message = f"Hello, {name}!"
    return message

print(greet("Ada"))
print(greet("Linus"))
```

- `def` inizia la definizione, seguito dal nome della funzione e dai suoi **parametri** tra parentesi.
- Il corpo indentato viene eseguito solo quando la funzione viene **chiamata**.
- `return` restituisce un valore a chi ha chiamato e termina la funzione.

Definire una funzione non la esegue. Chiamare `greet("Ada")` lega il parametro `name` all'**argomento** `"Ada"`, esegue il corpo, e l'espressione della chiamata vale il valore restituito.

## return non è print

Questa è la distinzione più importante della lezione. `print` mostra un valore a una persona; `return` restituisce un valore al codice che ha chiamato la funzione, così si può memorizzare, combinare o testare.

```python
def area_printed(w, h):
    print(w * h)

def area_returned(w, h):
    return w * h

total = area_returned(3, 4) + area_returned(2, 5)
print("Total area:", total)

result = area_printed(3, 4)
print("area_printed gave back:", result)
```

Una funzione senza `return` restituisce `None`. `area_printed` mostra 12, ma il suo *valore* è `None`, quindi non puoi sommarlo a niente.

> [!MISTAKE] Stampare invece di restituire
> Gli esercizi che testano le tue funzioni le chiamano e controllano il valore **restituito**. Una funzione che stampa la risposta giusta ma restituisce `None` non supera quei test — ed è più difficile da riusare nel codice reale.

```quiz id=py-fn-q1 type=predict skill=py-functions
? Che cosa stampa?
~~~
def double(x):
    return x * 2
    print("never")

y = double(double(3))
print(y)
~~~
= 12
> `return` termina la funzione, quindi `print("never")` non viene mai raggiunta. `double(3)` vale 6, e `double(6)` vale 12.
```

## Argomenti predefiniti e con nome

I parametri possono avere **valori predefiniti**, usati quando chi chiama omette quell'argomento. Chi chiama può anche passare gli argomenti **per nome**, in qualsiasi ordine:

```python
def price_with_vat(net, rate=0.22, rounded=True):
    gross = net * (1 + rate)
    return round(gross, 2) if rounded else gross

print(price_with_vat(100))
print(price_with_vat(100, 0.10))
print(price_with_vat(net=100, rounded=False, rate=0.04))
```

Gli argomenti con nome rendono le chiamate autoesplicative: `price_with_vat(100, rounded=False)` è più chiaro di un `False` da solo.

## Ambito: dove vivono i nomi

I nomi creati dentro una funzione (parametri compresi) sono **locali**: esistono solo mentre la funzione è in esecuzione e sono invisibili all'esterno.

```python error
def make_total():
    subtotal = 40
    return subtotal + 2

print(make_total())
print(subtotal)
```

L'ultima riga fallisce con un `NameError`: `subtotal` apparteneva alla chiamata di funzione, che è già terminata. Le funzioni dovrebbero ricevere i dati tramite i **parametri** e restituire i risultati con **return** — non leggendo e scrivendo variabili esterne. È questo che le rende prevedibili e testabili.

```quiz id=py-fn-q2 type=single skill=py-functions
? Quanto vale `result`?
~~~
def show(x):
    print(x)

result = show(5)
~~~
- `5`
+ `None`
- `"5"`
- Solleva un errore
> `show` stampa 5 ma non ha un `return`, quindi la chiamata vale `None`.
```

## Docstring e funzioni piccole

Una stringa subito dopo la riga del `def` è una **docstring**: documenta cosa fa la funzione e compare in `help()`. Tieni le funzioni piccole — un compito ciascuna — e dagli nomi con verbi: `calculate_total`, `is_valid_email`, `format_date`.

```python
def is_even(n):
    """Return True if n is divisible by 2."""
    return n % 2 == 0

for n in range(5):
    print(n, is_even(n))
```

> [!TIP] Funzioni che rispondono sì/no
> Le funzioni che restituiscono un booleano si leggono meglio con nomi come `is_…`, `has_…` o `can_…`, e possono restituire direttamente il confronto: `return n % 2 == 0` invece di un `if`/`else` che restituisce `True`/`False`.

```quiz id=py-fn-q3 type=predict skill=py-functions
? Che cosa stampa?
~~~
def label(n, unit="item"):
    return f"{n} {unit}" + ("s" if n != 1 else "")

print(label(1))
print(label(3, unit="box"))
~~~
= 1 item
= 3 boxs
> I valori predefiniti si applicano quando l'argomento manca. La regola del plurale è ingenua — «boxs» — un indizio che le regole del testo nel mondo reale meritano attenzione.
```

```exercise
py-ex-is-prime
```

```exercise
py-ex-average
```

> [!SUMMARY]
> - `def nome(parametri):` definisce una funzione; chiamarla esegue il corpo.
> - `return` restituisce un valore; senza, la chiamata vale `None`.
> - I valori predefiniti (`rate=0.22`) e gli argomenti con nome (`rate=0.1`) rendono le chiamate flessibili e leggibili.
> - Le variabili create dentro una funzione sono locali a quella chiamata.
