## Less boilerplate for data

Many classes exist mainly to hold data. Writing `__init__`, `__repr__` and `__eq__` for them by hand is repetitive. The `@dataclass` decorator generates all three from annotated fields:

```python
from dataclasses import dataclass

@dataclass
class Book:
    title: str
    author: str
    pages: int = 0

b = Book("Dune", "Frank Herbert", 412)
print(b)
print(b == Book("Dune", "Frank Herbert", 412))
b.pages += 1
print(b.pages)
```

Fields with defaults must come after fields without them — exactly like function parameters.

## Mutable defaults: field(default_factory=…)

The mutable-default trap applies here too, and dataclasses protect you: `tags: list[str] = []` raises an error. Use `field(default_factory=list)` to create a new list for each instance:

```python
from dataclasses import dataclass, field

@dataclass
class Playlist:
    name: str
    songs: list[str] = field(default_factory=list)

a = Playlist("Focus")
b = Playlist("Run")
a.songs.append("Clair de lune")
print(a.songs, b.songs)
```

## Frozen and ordered

`frozen=True` makes instances read-only — and therefore hashable, so they can be dict keys or set members. `order=True` adds `<`, `>` and friends, comparing fields in order:

```python
from dataclasses import dataclass

@dataclass(frozen=True, order=True)
class Version:
    major: int
    minor: int
    patch: int = 0

versions = [Version(1, 10), Version(1, 2, 5), Version(0, 9)]
print(sorted(versions)[-1])
print(Version(1, 2) in {Version(1, 2, 0)})
try:
    versions[0].major = 2
except Exception as err:
    print(type(err).__name__)
```

```quiz id=py2-dc-q1 type=predict skill=py2-dataclasses
? What does this print?
~~~
from dataclasses import dataclass

@dataclass(order=True)
class Card:
    rank: int
    suit: str

print(max([Card(10, "♠"), Card(12, "♥"), Card(12, "♣")]))
~~~
= Card(rank=12, suit='♥')
> Fields are compared in order: rank first, then suit. Both 12s tie on rank, and '♥' sorts after '♣' (higher code point), so it is the maximum.
```

## Validation in __post_init__

The generated `__init__` calls `__post_init__` (if you define it) after setting the fields — the place to validate or derive values:

```python
from dataclasses import dataclass, field

@dataclass
class Temperature:
    celsius: float
    fahrenheit: float = field(init=False)

    def __post_init__(self):
        if self.celsius < -273.15:
            raise ValueError("below absolute zero")
        self.fahrenheit = self.celsius * 9 / 5 + 32

print(Temperature(25))
try:
    Temperature(-300)
except ValueError as err:
    print("error:", err)
```

`field(init=False)` keeps `fahrenheit` out of the constructor because it is computed.

```quiz id=py2-dc-q2 type=truefalse skill=py2-dataclasses
? A plain `@dataclass` (not frozen) can be used as a dictionary key.
= false
> A normal dataclass defines `__eq__` and sets `__hash__` to `None`, because its fields can change. `frozen=True` (or `unsafe_hash=True`) makes it hashable.
```

```quiz id=py2-dc-q3 type=single skill=py2-dataclasses
? How do you give each instance its own empty dict in a dataclass field?
- `data: dict = {}`
- `data: dict = dict`
+ `data: dict = field(default_factory=dict)`
- `data: dict = None`
> `default_factory` is called for every new instance. A literal `{}` would be shared, so dataclasses reject it.
```

```exercise
py2-ex-money
```

> [!SUMMARY]
> - `@dataclass` writes `__init__`, `__repr__` and `__eq__` from annotated fields.
> - Use `field(default_factory=list)` for mutable defaults.
> - `frozen=True` makes instances immutable and hashable; `order=True` adds comparisons.
> - `__post_init__` validates and computes derived fields.
