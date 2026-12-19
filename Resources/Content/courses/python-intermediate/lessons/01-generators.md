## What a for loop really does

Every `for` loop in Python follows the same protocol. It asks the object for an **iterator** with `iter()`, then calls `next()` on it until a `StopIteration` exception says there is nothing left:

```python
colors = ["red", "green", "blue"]
it = iter(colors)
print(next(it))
print(next(it))
print(next(it))
try:
    next(it)
except StopIteration:
    print("done")
```

Lists, strings, dicts, files and ranges are **iterables**: they can hand out iterators. An iterator remembers *where it is*, which is why it can only be traversed once:

```python
it = iter([1, 2, 3])
print(list(it))
print(list(it))
```

The second `list(it)` is empty: the iterator is exhausted.

> [!DEFINITION] Iterable vs iterator
> An **iterable** can produce an iterator (`iter(x)` works). An **iterator** produces values one at a time with `next()` and is itself iterable. A list is iterable but not an iterator.

## Generator functions

Writing an iterator class by hand is tedious. A **generator function** does it for you: any function containing `yield` returns a generator, and its body runs lazily — up to the next `yield` each time a value is requested.

```python
def countdown(n):
    print("starting")
    while n > 0:
        yield n
        n -= 1
    print("finished")

gen = countdown(3)
print("created")
for value in gen:
    print(value)
```

Notice that `"starting"` is printed only when the loop asks for the first value, *after* `"created"`. Between two values the function is paused, with all its local variables intact.

```quiz id=py2-gen-q1 type=predict skill=py2-iteration
? What does this print?
~~~
def evens(limit):
    for n in range(limit):
        if n % 2 == 0:
            yield n

g = evens(7)
print(next(g), next(g), list(g))
~~~
= 0 2 [4, 6]
> The first two `next` calls take 0 and 2; `list(g)` collects what is left of the same generator.
```

## Lazy pipelines

Generators compose. Each step pulls one item from the previous step, so a pipeline over a huge (or infinite!) input uses almost no memory:

```python
def numbers():
    n = 1
    while True:          # infinite — fine, because it's lazy
        yield n
        n += 1

def squares(items):
    for x in items:
        yield x * x

def take(items, count):
    for i, x in enumerate(items):
        if i == count:
            return
        yield x

print(list(take(squares(numbers()), 5)))
```

The standard library already has many such building blocks in `itertools`:

```python
from itertools import count, islice, chain

print(list(islice(count(10, 5), 4)))
print(list(chain("ab", [1, 2])))
```

> [!TIP] Generator expressions
> `(x * x for x in items)` is a one-line generator. Use it directly inside `sum`, `max`, `any`, `"".join(...)`: `sum(len(w) for w in words)`.

```quiz id=py2-gen-q2 type=truefalse skill=py2-iteration
? Calling a generator function immediately runs its body up to the first `yield`.
= false
> Calling it only creates the generator object. The body starts running on the first `next()` (or the first iteration of a loop).
```

```quiz id=py2-gen-q3 type=single skill=py2-iteration
? Why can't you loop twice over the same generator?
- Generators are deleted after the first loop
+ A generator is an iterator: once exhausted it has no more values
- `for` loops close every object they use
- Generators can only be used with `next()`
> Like every iterator, a generator remembers its position. To loop again, call the generator function again to get a fresh one.
```

```exercise
py2-ex-chunks
```

> [!SUMMARY]
> - `for` uses `iter()` and `next()` until `StopIteration`.
> - A function with `yield` returns a lazy generator that pauses between values.
> - Generators chain into memory-friendly pipelines; `itertools` has ready-made pieces.
> - Iterators are single-use: create a new one to iterate again.
