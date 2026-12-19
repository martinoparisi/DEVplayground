## Le funzioni sono valori

In Python una funzione è un oggetto come tutti gli altri: puoi memorizzarla in una variabile, metterla in una lista, passarla a un'altra funzione o restituirla.

```python
def shout(text):
    return text.upper() + "!"

def whisper(text):
    return text.lower() + "..."

def speak(style, text):
    return style(text)

for style in [shout, whisper]:
    print(speak(style, "Hello"))
```

## Closure

Una funzione definita dentro un'altra può usare le variabili della funzione esterna — e le mantiene in vita dopo che la funzione esterna è terminata. Quell'ambiente ricordato è una **closure**:

```python
def make_multiplier(factor):
    def multiply(x):
        return x * factor
    return multiply

double = make_multiplier(2)
triple = make_multiplier(3)
print(double(10), triple(10))
```

Ogni chiamata a `make_multiplier` crea un nuovo `multiply` con il proprio `factor`. Per *cambiare* una variabile dell'ambito esterno (non solo leggerla), dichiarala `nonlocal`:

```python
def make_counter():
    count = 0
    def increment():
        nonlocal count
        count += 1
        return count
    return increment

counter = make_counter()
counter()
counter()
print(counter())
```

## Decoratori

Un **decoratore** è una funzione che prende una funzione e ne restituisce una nuova che aggiunge un comportamento attorno a essa. La sintassi `@` è una scorciatoia: `@timed` sopra `def f` significa `f = timed(f)`.

```python
import functools

def logged(func):
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        print(f"calling {func.__name__}{args}")
        result = func(*args, **kwargs)
        print(f"{func.__name__} returned {result}")
        return result
    return wrapper

@logged
def add(a, b):
    """Add two numbers."""
    return a + b

add(2, 3)
print(add.__name__, "-", add.__doc__)
```

`wrapper` accetta `*args, **kwargs` così funziona con qualsiasi firma, e `functools.wraps` gli copia il nome e la docstring originali — senza, `add.__name__` sarebbe `"wrapper"`.

```quiz id=py2-dec-q1 type=predict skill=py2-decorators
? Che cosa stampa?
~~~
def twice(func):
    def wrapper(x):
        return func(func(x))
    return wrapper

@twice
def plus_three(x):
    return x + 3

print(plus_three(1))
~~~
= 7
> `plus_three` viene sostituita da `wrapper`, che applica due volte la funzione originale: 1 + 3 + 3.
```

## Cache con lru_cache

La libreria standard include decoratori utili. `functools.lru_cache` ricorda i risultati, così le chiamate ripetute con gli stessi argomenti rispondono all'istante:

```python
import functools

@functools.lru_cache(maxsize=None)
def fib(n):
    return n if n < 2 else fib(n - 1) + fib(n - 2)

print(fib(80))
print(fib.cache_info().hits > 0)
```

Senza la cache, `fib(80)` farebbe migliaia di miliardi di chiamate ricorsive; con la cache, ogni valore viene calcolato una volta sola.

> [!WARNING] Metti in cache solo funzioni pure
> Una funzione in cache deve restituire lo stesso risultato per gli stessi argomenti e non avere effetti collaterali. Gli argomenti devono essere hashable (niente liste o dizionari).

```quiz id=py2-dec-q2 type=single skill=py2-decorators
? `@retry` scritto sopra `def fetch(): ...` equivale a…
- `retry = fetch(retry)`
+ `fetch = retry(fetch)`
- `fetch = retry()`
- `retry(fetch())`
> Il decoratore riceve l'oggetto funzione e il suo valore di ritorno sostituisce il nome `fetch`.
```

```quiz id=py2-dec-q3 type=truefalse skill=py2-decorators
? Senza `functools.wraps`, una funzione decorata mantiene il suo `__name__` originale.
= false
> Il nome ora si riferisce al wrapper, quindi `__name__` è `"wrapper"` a meno che `wraps` non copi i metadati.
```

```exercise
py2-ex-count-calls
```

> [!SUMMARY]
> - Le funzioni sono oggetti: passale in giro, memorizzale, restituiscile.
> - Una closure ricorda le variabili dell'ambito in cui è stata creata; `nonlocal` le permette di cambiarle.
> - Un decoratore avvolge una funzione: `@deco` significa `f = deco(f)`; usa `functools.wraps`.
> - `functools.lru_cache` memorizza i risultati delle funzioni pure.
