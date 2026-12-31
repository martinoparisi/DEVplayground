---
id: py2-ex-vector
title: A Vector that behaves like a built-in
kind: write
difficulty: intermediate
runtime: python
lesson: py2-dunder
skills: py2-dunder
---
## Description
Complete `Vector(*components)` so that it supports:

- `repr` → `Vector(3, 4)`; `len`, iteration and indexing (`v[0]`);
- `v + w` (same length, otherwise `ValueError("dimensions differ")`), `v * 2` and `2 * v`;
- `==` with another `Vector` (comparing with anything else is `False`);
- `abs(v)` → Euclidean length (`abs(Vector(3, 4))` is `5.0`) and `bool(v)` → `False` only for the zero vector.

## Objective
Implement special methods so a class works with Python's operators and built-ins.

## Starter
```python
class Vector:
    def __init__(self, *components):
        self._components = tuple(components)
```

## Solution
```python
import math


class Vector:
    def __init__(self, *components):
        self._components = tuple(components)

    def __repr__(self):
        return f"Vector({', '.join(repr(c) for c in self._components)})"

    def __len__(self):
        return len(self._components)

    def __iter__(self):
        return iter(self._components)

    def __getitem__(self, index):
        return self._components[index]

    def __eq__(self, other):
        return isinstance(other, Vector) and self._components == other._components

    def __add__(self, other):
        if len(self) != len(other):
            raise ValueError("dimensions differ")
        return Vector(*(a + b for a, b in zip(self, other)))

    def __mul__(self, scalar):
        return Vector(*(c * scalar for c in self))

    __rmul__ = __mul__

    def __abs__(self):
        return math.hypot(*self)

    def __bool__(self):
        return any(self)
```

## Explanation
Each operator maps to a method: `+` → `__add__`, `*` → `__mul__`, and `2 * v` → `__rmul__` because `int` doesn't know how to multiply a `Vector`. Once `__iter__` exists, the other methods can loop over `self` directly — `zip(self, other)`, `math.hypot(*self)`, `any(self)`.

## Hints
1. Start with `__repr__`, `__len__`, `__iter__` and `__getitem__` — they just forward to the tuple.
2. `__add__`: check lengths, then `Vector(*(a + b for a, b in zip(self, other)))`.
3. `__rmul__ = __mul__` handles `2 * v`; `math.hypot(*self)` computes the length.

## Tests
```test name="Operators"
@@append
v = Vector(3, 4)
w = Vector(1, -2)
print(v + w, v * 2, 2 * v, abs(v), len(v), list(v), v[1])
@@expect
Vector(4, 2) Vector(6, 8) Vector(6, 8) 5.0 2 [3, 4] 4
```
```test name="Equality and truth"
@@append
print(Vector(1, 2) == Vector(1, 2), Vector(1, 2) == (1, 2), bool(Vector(0, 0)), bool(Vector(0, 1)))
@@expect
True False False True
```
```test name="Errors and sum" hidden
@@append
try:
    Vector(1, 2) + Vector(1, 2, 3)
except ValueError as err:
    print(err)
print(sum([Vector(1, 1), Vector(2, 2)], Vector(0, 0)))
@@expect
dimensions differ
Vector(3, 3)
```
