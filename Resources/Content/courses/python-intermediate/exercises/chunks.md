---
id: py2-ex-chunks
title: Lazy chunks
kind: write
difficulty: intermediate
runtime: python
lesson: py2-generators
skills: py2-iteration
---
## Description
Write a **generator** `chunks(items, size)` that yields lists of `size` consecutive items taken from any iterable; the last list may be shorter. It must be lazy: it works on infinite iterators such as `itertools.count()`. A `size` smaller than 1 raises `ValueError`.

## Objective
Write a generator that consumes its input one item at a time.

## Checks
- require `yield` Make `chunks` a generator function.

## Starter
```python
def chunks(items, size):
    """Yield lists of at most `size` consecutive items from `items`."""
    return []
```

## Solution
```python
def chunks(items, size):
    """Yield lists of at most `size` consecutive items from `items`."""
    if size < 1:
        raise ValueError("size must be at least 1")
    batch = []
    for item in items:
        batch.append(item)
        if len(batch) == size:
            yield batch
            batch = []
    if batch:
        yield batch
```

## Explanation
The generator keeps a small `batch` and yields it whenever it is full, so it never needs the whole input: that is why it works with an infinite `count()`. After the loop, a partial batch is yielded only if it is not empty. The size check runs when iteration starts, because a generator's body only begins on the first `next()`.

## Hints
1. Collect items in a list `batch`; when `len(batch) == size`, `yield batch` and start a new list.
2. After the loop, yield what is left — but only if there is something.
3. Check `size < 1` at the top and `raise ValueError(...)`.

## Tests
```test name="Pairs"
@@append
print(list(chunks([1, 2, 3, 4, 5], 2)))
@@expect
[[1, 2], [3, 4], [5]]
```
```test name="Any iterable"
@@append
print(list(chunks("abcdef", 3)))
@@expect
[['a', 'b', 'c'], ['d', 'e', 'f']]
```
```test name="Works lazily"
@@append
from itertools import count
g = chunks(count(1), 3)
print(next(g), next(g))
@@expect
[1, 2, 3] [4, 5, 6]
```
```test name="Edge cases" hidden
@@append
print(list(chunks([], 4)))
try:
    list(chunks([1], 0))
except ValueError:
    print("ValueError")
@@expect
[]
ValueError
```
