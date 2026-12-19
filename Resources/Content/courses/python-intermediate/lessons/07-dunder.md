## Making objects feel built-in

Python's syntax is powered by **special methods** (also called *dunder* methods, for the double underscores). `len(x)` calls `x.__len__()`, `a + b` calls `a.__add__(b)`, `x[i]` calls `x.__getitem__(i)`. Implement them and your objects work with the language's syntax.

## repr and str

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

`print` uses `__str__`; containers, the REPL and `!r` use `__repr__`. A good `__repr__` looks like the code that recreates the object.

## Equality and ordering

By default two objects are equal only if they are the *same* object. Define `__eq__` to compare values, and `__lt__` to make sorting work:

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

## Containers: len, iteration, indexing, in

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

Because `__getitem__` forwards to the list, slices work too.

```quiz id=py2-dunder-q1 type=predict skill=py2-dunder
? What does this print?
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
> `len()` calls `__len__`; `bool()` (and `if`) call `__bool__`, which here is true only with more than one item.
```

## Properties

A `@property` looks like an attribute from the outside but runs a method — ideal for computed values or validation, without changing how callers use the object:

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
? Which method makes `a < b` work for your class?
- `__less__`
+ `__lt__`
- `__cmp__`
- `__compare__`
> The rich comparison methods are `__lt__`, `__le__`, `__gt__`, `__ge__`, `__eq__`, `__ne__`. `sorted` only needs `__lt__`.
```

```quiz id=py2-dunder-q3 type=truefalse skill=py2-dunder
? If a class defines `__repr__` but not `__str__`, `print(obj)` uses `__repr__`.
= true
> `object.__str__` falls back to `__repr__`, so defining a good `__repr__` covers both.
```

```exercise
py2-ex-vector
```

> [!SUMMARY]
> - Special methods connect your classes to Python syntax: `len`, `+`, `[]`, `in`, `for`, `print`.
> - `__repr__` for developers, `__str__` for users.
> - `__eq__` compares values; `__lt__` enables sorting.
> - `@property` turns methods into computed or validated attributes.
