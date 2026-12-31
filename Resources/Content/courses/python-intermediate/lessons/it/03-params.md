## Un numero qualsiasi di argomenti

`print` accetta un valore, tre o nessuno. Anche le tue funzioni possono farlo. Un parametro scritto `*args` raccoglie gli argomenti **posizionali** in più in una tupla; `**kwargs` raccoglie gli argomenti **con nome** in più in un dizionario:

```python
def report(title, *args, **kwargs):
    print("title:", title)
    print("args:", args)
    print("kwargs:", kwargs)

report("Sales", 10, 20, region="north", year=2026)
```

I nomi `args` e `kwargs` sono solo una convenzione — il lavoro lo fanno gli asterischi.

```python
def average(*numbers):
    if not numbers:
        return 0
    return sum(numbers) / len(numbers)

print(average(4, 8, 6), average())
```

## Spacchettare in una chiamata

Gli asterischi funzionano anche al contrario: `*` distribuisce una sequenza in argomenti posizionali e `**` distribuisce un dizionario in argomenti con nome.

```python
def greet(greeting, name, punctuation="!"):
    return f"{greeting}, {name}{punctuation}"

parts = ["Hello", "Ada"]
options = {"punctuation": "?"}
print(greet(*parts))
print(greet(*parts, **options))
```

## Parametri solo con nome

I parametri dopo un `*` isolato devono essere passati **per nome**. Usali per flag e opzioni, così le chiamate restano leggibili:

```python
def resize(image, *, width, height, keep_ratio=True):
    return f"{image}: {width}x{height} keep_ratio={keep_ratio}"

print(resize("photo.png", width=800, height=600))
print(resize("logo.png", width=64, height=64, keep_ratio=False))
```

`resize("photo.png", 800, 600)` solleverebbe un `TypeError`: nessuno deve indovinare quale numero sia la larghezza.

```quiz id=py2-params-q1 type=predict skill=py2-functions
? Che cosa stampa?
~~~
def f(a, *rest, sep="-", **named):
    return sep.join(str(x) for x in (a, *rest)), sorted(named)

print(f(1, 2, 3, sep="+", z=0, b=1))
~~~
= ('1+2+3', ['b', 'z'])
> `a` vale 1, `rest` è `(2, 3)`, `sep` viene preso per nome e le parole chiave rimanenti finiscono in `named`. La funzione restituisce una tupla.
```

## La trappola del default modificabile

I valori predefiniti vengono valutati **una volta**, quando viene eseguita l'istruzione `def` — non a ogni chiamata. Un default modificabile (una lista, un dizionario o un set) è quindi condiviso tra le chiamate:

```python
def add_item(item, basket=[]):
    basket.append(item)
    return basket

print(add_item("apple"))
print(add_item("pear"))
```

La seconda chiamata vede ancora la mela! La soluzione è usare `None` come segnaposto e creare un oggetto nuovo all'interno:

```python
def add_item(item, basket=None):
    if basket is None:
        basket = []
    basket.append(item)
    return basket

print(add_item("apple"))
print(add_item("pear"))
```

> [!MISTAKE] Default modificabili
> Non scrivere mai `def f(x=[])`, `def f(x={})` o `def f(x=set())`. Usa `x=None` e costruisci la collezione dentro la funzione.

```quiz id=py2-params-q2 type=truefalse skill=py2-functions
? Dentro `def f(**kwargs)`, `kwargs` è un dizionario.
= true
> Gli argomenti con nome in più vengono raccolti in un dizionario che associa i nomi ai valori.
```

```quiz id=py2-params-q3 type=single skill=py2-functions
? Data `def move(*, dx, dy)`, quale chiamata funziona?
- `move(1, 2)`
+ `move(dy=2, dx=1)`
- `move(1, dy=2)`
- `move([1, 2])`
> Il `*` isolato rende `dx` e `dy` solo con nome: vanno nominati entrambi, in qualsiasi ordine.
```

```exercise
py2-ex-describe
```

> [!SUMMARY]
> - `*args` raccoglie gli argomenti posizionali in più (tupla), `**kwargs` quelli con nome in più (dizionario).
> - `*seq` e `**mapping` spacchettano valori in una chiamata.
> - I parametri dopo un `*` isolato si passano solo per nome.
> - I default vengono valutati una volta: usa `None` invece di un default modificabile.
