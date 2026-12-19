---
id: py2-ex-money
title: An immutable Money type
kind: write
difficulty: intermediate
runtime: python
lesson: py2-dataclasses
skills: py2-dataclasses
---
## Description
Turn `Money` into a **frozen** dataclass with `cents: int` and `currency: str = "EUR"`:

- `__post_init__` raises `ValueError("invalid currency: …")` unless the currency is exactly three upper-case letters;
- `a + b` returns a new `Money`; different currencies raise `ValueError("currency mismatch")`;
- `str(Money(1250))` is `12.50 EUR` (amounts are never negative);
- `split(parts)` divides the amount into `parts` amounts that add up exactly, giving the leftover cents to the first ones: `Money(1000).split(3)` → `3.34`, `3.33`, `3.33`.

Instances must be hashable (usable as dict keys).

## Objective
Model a value object with a frozen dataclass and validation.

## Starter
```python
from dataclasses import dataclass


@dataclass
class Money:
    cents: int
    currency: str = "EUR"
```

## Solution
```python
from dataclasses import dataclass


@dataclass(frozen=True)
class Money:
    cents: int
    currency: str = "EUR"

    def __post_init__(self):
        if len(self.currency) != 3 or not self.currency.isalpha() or not self.currency.isupper():
            raise ValueError(f"invalid currency: {self.currency}")

    def __add__(self, other):
        if self.currency != other.currency:
            raise ValueError("currency mismatch")
        return Money(self.cents + other.cents, self.currency)

    def __str__(self):
        return f"{self.cents // 100}.{self.cents % 100:02d} {self.currency}"

    def split(self, parts):
        base, extra = divmod(self.cents, parts)
        return [Money(base + (1 if i < extra else 0), self.currency) for i in range(parts)]
```

## Explanation
Storing cents as an integer avoids floating-point rounding errors entirely. `frozen=True` makes every operation return a new value and gives the class a hash, so equal amounts work as dict keys. `divmod` gives the base share and the leftover cents, which are spread one by one so nothing is lost.

## Hints
1. `@dataclass(frozen=True)` and a `__post_init__` that checks `len(...) == 3`, `isalpha()` and `isupper()`.
2. `__str__`: `f"{self.cents // 100}.{self.cents % 100:02d} {self.currency}"`.
3. `base, extra = divmod(self.cents, parts)`; the first `extra` parts get one more cent.

## Tests
```test name="Adding and hashing"
@@append
a = Money(1250)
b = Money(399)
print(a + b, a == Money(1250, "EUR"), {a: "ok"}[Money(1250)])
@@expect
16.49 EUR True ok
```
```test name="Exact split"
@@append
print([str(m) for m in Money(1000).split(3)], sum(m.cents for m in Money(1001).split(4)))
@@expect
['3.34 EUR', '3.33 EUR', '3.33 EUR'] 1001
```
```test name="Validation and immutability" hidden
@@append
for make in [lambda: Money(100, "eur"), lambda: Money(100) + Money(100, "USD")]:
    try:
        make()
    except ValueError as err:
        print(err)
try:
    Money(5).cents = 6
except Exception as err:
    print(type(err).__name__)
@@expect
invalid currency: eur
currency mismatch
FrozenInstanceError
```
