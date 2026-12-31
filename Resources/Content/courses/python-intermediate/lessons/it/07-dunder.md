## Oggetti che sembrano integrati

La sintassi di Python è alimentata dai **metodi speciali** (detti anche metodi *dunder*, per i doppi trattini bassi). `len(x)` chiama `x.__len__()`, `a + b` chiama `a.__add__(b)`, `x[i]` chiama `x.__getitem__(i)`. Implementali e i tuoi oggetti funzioneranno con la sintassi del linguaggio.

## repr e str

```python
class Point:
    def __init__(self, x, y):
        self.x, self.y = x, y

    def __repr__(self):
        return f"Point({self.x}, {self.y})"

    def __str__(self):
        return f"({self.x}, {self.y})"

p = Point(2, 3)
print(p)
print([p])
print(f"{p!r}")
```

`print` usa `__str__`; i contenitori, la REPL e `!r` usano `__repr__`. Un buon `__repr__` somiglia al codice che ricrea l'oggetto.

## Uguaglianza e ordinamento

Per default due oggetti sono uguali solo se sono *lo stesso* oggetto. Definisci `__eq__` per confrontare i valori, e `__lt__` per far funzionare l'ordinamento:

```python
class Money:
    def __init__(self, cents):
        self.cents = cents

    def __eq__(self, other):
        return isinstance(other, Money) and self.cents == other.cents

    def __lt__(self, other):
        return self.cents < other.cents

    def __add__(self, other):
        return Money(self.cents + other.cents)

    def __repr__(self):
        return f"Money({self.cents})"

print(Money(150) == Money(150), Money(150) is Money(150))
print(sorted([Money(300), Money(50), Money(120)]))
print(Money(150) + Money(75))
```

## Contenitori: len, iterazione, indicizzazione, in

```python
class Deck:
    def __init__(self, cards):
        self._cards = list(cards)

    def __len__(self):
        return len(self._cards)

    def __getitem__(self, index):
        return self._cards[index]

    def __contains__(self, card):
        return card in self._cards

    def __iter__(self):
        return iter(self._cards)

deck = Deck(["A♠", "K♥", "7♣", "2♦"])
print(len(deck), deck[0], deck[-1], deck[1:3])
print("K♥" in deck, [c for c in deck if "♣" in c])
```

Poiché `__getitem__` inoltra alla lista, funzionano anche le slice.

```quiz id=py2-dunder-q1 type=predict skill=py2-dunder
? Che cosa stampa?
~~~
class Box:
    def __init__(self, *items):
        self.items = items
    def __len__(self):
        return len(self.items)
    def __bool__(self):
        return len(self) > 1

print(len(Box(1, 2, 3)), bool(Box(1)), bool(Box(1, 2)))
~~~
= 3 False True
> `len()` chiama `__len__`; `bool()` (e `if`) chiamano `__bool__`, che qui è vero solo con più di un elemento.
```

## Proprietà

Una `@property` sembra un attributo dall'esterno ma esegue un metodo — ideale per valori calcolati o validazioni, senza cambiare il modo in cui chi chiama usa l'oggetto:

```python
class Rectangle:
    def __init__(self, width, height):
        self.width = width
        self.height = height

    @property
    def area(self):
        return self.width * self.height

    @property
    def width(self):
        return self._width

    @width.setter
    def width(self, value):
        if value <= 0:
            raise ValueError("width must be positive")
        self._width = value

r = Rectangle(3, 4)
print(r.area)
r.width = 5
print(r.area)
try:
    r.width = -1
except ValueError as err:
    print(err)
```

```quiz id=py2-dunder-q2 type=single skill=py2-dunder
? Quale metodo fa funzionare `a < b` per la tua classe?
- `__less__`
+ `__lt__`
- `__cmp__`
- `__compare__`
> I metodi di confronto sono `__lt__`, `__le__`, `__gt__`, `__ge__`, `__eq__`, `__ne__`. A `sorted` basta `__lt__`.
```

```quiz id=py2-dunder-q3 type=truefalse skill=py2-dunder
? Se una classe definisce `__repr__` ma non `__str__`, `print(obj)` usa `__repr__`.
= true
> `object.__str__` ripiega su `__repr__`, quindi un buon `__repr__` copre entrambi i casi.
```

```exercise
py2-ex-vector
```

> [!SUMMARY]
> - I metodi speciali collegano le tue classi alla sintassi di Python: `len`, `+`, `[]`, `in`, `for`, `print`.
> - `__repr__` per chi sviluppa, `__str__` per chi usa.
> - `__eq__` confronta i valori; `__lt__` abilita l'ordinamento.
> - `@property` trasforma i metodi in attributi calcolati o validati.
