## Any number of arguments

`print` accepts one value, three, or none. Your functions can too. A parameter written `*args` collects extra **positional** arguments into a tuple; `**kwargs` collects extra **keyword** arguments into a dict:

```python
def report(title, *args, **kwargs):
    print("title:", title)
    print("args:", args)
    print("kwargs:", kwargs)

report("Sales", 10, 20, region="north", year=2026)
```

The names `args` and `kwargs` are only a convention — the stars do the work.

```python
def average(*numbers):
    if not numbers:
        return 0
    return sum(numbers) / len(numbers)

print(average(4, 8, 6), average())
```

## Unpacking into a call

The stars also work the other way around: `*` spreads a sequence into positional arguments and `**` spreads a dict into keyword arguments.

```python
def greet(greeting, name, punctuation="!"):
    return f"{greeting}, {name}{punctuation}"

parts = ["Hello", "Ada"]
options = {"punctuation": "?"}
print(greet(*parts))
print(greet(*parts, **options))
```

## Keyword-only parameters

Parameters after a bare `*` must be passed **by name**. Use them for flags and options, so calls stay readable:

```python
def resize(image, *, width, height, keep_ratio=True):
    return f"{image}: {width}x{height} keep_ratio={keep_ratio}"

print(resize("photo.png", width=800, height=600))
print(resize("logo.png", width=64, height=64, keep_ratio=False))
```

`resize("photo.png", 800, 600)` would raise a `TypeError`: nobody has to guess which number is the width.

```quiz id=py2-params-q1 type=predict skill=py2-functions
? What does this print?
~~~
def f(a, *rest, sep="-", **named):
    return sep.join(str(x) for x in (a, *rest)), sorted(named)

print(f(1, 2, 3, sep="+", z=0, b=1))
~~~
= ('1+2+3', ['b', 'z'])
> `a` is 1, `rest` is `(2, 3)`, `sep` is taken by name, and the remaining keywords land in `named`. The function returns a tuple.
```

## The mutable default trap

Default values are evaluated **once**, when the `def` statement runs — not on every call. A mutable default (a list, dict or set) is therefore shared between calls:

```python
def add_item(item, basket=[]):
    basket.append(item)
    return basket

print(add_item("apple"))
print(add_item("pear"))
```

The second call still sees the apple! The fix is to use `None` as a marker and create a fresh object inside:

```python
def add_item(item, basket=None):
    if basket is None:
        basket = []
    basket.append(item)
    return basket

print(add_item("apple"))
print(add_item("pear"))
```

> [!MISTAKE] Mutable defaults
> Never write `def f(x=[])`, `def f(x={})` or `def f(x=set())`. Use `x=None` and build the collection inside the function.

```quiz id=py2-params-q2 type=truefalse skill=py2-functions
? Inside `def f(**kwargs)`, `kwargs` is a dictionary.
= true
> Extra keyword arguments are collected into a dict mapping names to values.
```

```quiz id=py2-params-q3 type=single skill=py2-functions
? Given `def move(*, dx, dy)`, which call works?
- `move(1, 2)`
+ `move(dy=2, dx=1)`
- `move(1, dy=2)`
- `move([1, 2])`
> The bare `*` makes `dx` and `dy` keyword-only: both must be named, in any order.
```

```exercise
py2-ex-describe
```

> [!SUMMARY]
> - `*args` collects extra positional arguments (tuple), `**kwargs` extra keyword arguments (dict).
> - `*seq` and `**mapping` unpack values into a call.
> - Parameters after a bare `*` are keyword-only.
> - Defaults are evaluated once: use `None` instead of a mutable default.
