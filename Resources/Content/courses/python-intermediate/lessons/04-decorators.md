## Functions are values

In Python a function is an object like any other: you can store it in a variable, put it in a list, pass it to another function or return it.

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

## Closures

A function defined inside another one can use the outer function's variables — and it keeps them alive after the outer function returns. That remembered environment is a **closure**:

```python
def make_multiplier(factor):
    def multiply(x):
        return x * factor
    return multiply

double = make_multiplier(2)
triple = make_multiplier(3)
print(double(10), triple(10))
```

Each call to `make_multiplier` creates a new `multiply` with its own `factor`. To *change* an enclosing variable (not just read it), declare it `nonlocal`:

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

## Decorators

A **decorator** is a function that takes a function and returns a new one that adds behaviour around it. The `@` syntax is a shortcut: `@timed` above `def f` means `f = timed(f)`.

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

`wrapper` accepts `*args, **kwargs` so it works with any signature, and `functools.wraps` copies the original name and docstring onto it — without it, `add.__name__` would be `"wrapper"`.

```quiz id=py2-dec-q1 type=predict skill=py2-decorators
? What does this print?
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
> `plus_three` is replaced by `wrapper`, which applies the original function two times: 1 + 3 + 3.
```

## Caching with lru_cache

The standard library ships useful decorators. `functools.lru_cache` remembers results, so repeated calls with the same arguments return instantly:

```python
import functools

@functools.lru_cache(maxsize=None)
def fib(n):
    return n if n < 2 else fib(n - 1) + fib(n - 2)

print(fib(80))
print(fib.cache_info().hits > 0)
```

Without the cache, `fib(80)` would make trillions of recursive calls; with it, each value is computed once.

> [!WARNING] Only cache pure functions
> A cached function must return the same result for the same arguments and have no side effects. Arguments must be hashable (no lists or dicts).

```quiz id=py2-dec-q2 type=single skill=py2-decorators
? `@retry` written above `def fetch(): ...` is equivalent to…
- `retry = fetch(retry)`
+ `fetch = retry(fetch)`
- `fetch = retry()`
- `retry(fetch())`
> The decorator receives the function object and its return value replaces the name `fetch`.
```

```quiz id=py2-dec-q3 type=truefalse skill=py2-decorators
? Without `functools.wraps`, a decorated function keeps its original `__name__`.
= false
> The name now refers to the wrapper, so `__name__` is `"wrapper"` unless `wraps` copies the metadata.
```

```exercise
py2-ex-count-calls
```

> [!SUMMARY]
> - Functions are objects: pass them around, store them, return them.
> - A closure remembers the variables of the scope where it was created; `nonlocal` lets it change them.
> - A decorator wraps a function: `@deco` means `f = deco(f)`; use `functools.wraps`.
> - `functools.lru_cache` memoises pure functions.
