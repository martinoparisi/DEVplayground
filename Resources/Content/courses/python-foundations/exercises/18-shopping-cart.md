---
id: py-ex-shopping-cart
title: Shopping cart class
kind: write
difficulty: intermediate
runtime: python
lesson: py-classes
skills: py-oop, py-dicts, py-errors
---
## Description
Write a class `Cart`:

- `Cart()` creates an empty cart.
- `add(name, price, quantity=1)` adds items. Adding a name that is already in the cart increases its quantity. Raise `ValueError` if `price` is negative or `quantity` is less than 1.
- `remove(name)` removes the item completely; raise `KeyError` if it is not in the cart.
- `count()` returns the total quantity of items.
- `total()` returns the total price, rounded to 2 decimals.

## Objective
Design a class that keeps its data valid.

## Starter
```python
class Cart:
    def __init__(self):
        pass

    def add(self, name, price, quantity=1):
        pass

    def remove(self, name):
        pass

    def count(self):
        pass

    def total(self):
        pass
```

## Solution
```python
class Cart:
    def __init__(self):
        self.items = {}

    def add(self, name, price, quantity=1):
        if price < 0:
            raise ValueError("price cannot be negative")
        if quantity < 1:
            raise ValueError("quantity must be at least 1")
        if name in self.items:
            self.items[name]["quantity"] += quantity
        else:
            self.items[name] = {"price": price, "quantity": quantity}

    def remove(self, name):
        if name not in self.items:
            raise KeyError(name)
        del self.items[name]

    def count(self):
        return sum(item["quantity"] for item in self.items.values())

    def total(self):
        return round(sum(item["price"] * item["quantity"] for item in self.items.values()), 2)
```

## Explanation
A dict keyed by item name makes "add more of the same item" and "remove by name" direct. Validation in `add` guarantees the cart never contains impossible data.

## Hints
1. Store the items in an attribute created in `__init__`, e.g. a dict from name to price and quantity.
2. In `add`, validate first, then either create the entry or increase its quantity.
3. `count` and `total` can be sums over `self.items.values()`; round the total with `round(..., 2)`.

## Tests
```test name="Totals"
@@append
c = Cart()
c.add("apple", 0.5, 4)
c.add("bread", 2.2)
print(c.total(), c.count())
@@expect
4.2 5
```
```test name="Same item twice"
@@append
c = Cart()
c.add("tea", 1.5)
c.add("tea", 1.5, 2)
print(c.count(), c.total())
@@expect
3 4.5
```
```test name="Invalid input is rejected"
@@append
c = Cart()
for args in [("x", -1), ("y", 1, 0)]:
    try:
        c.add(*args)
        print("accepted")
    except ValueError:
        print("rejected")
@@expect
rejected
rejected
```
```test name="Remove" hidden
@@append
c = Cart()
c.add("a", 1)
c.remove("a")
print(c.count(), c.total() == 0)
try:
    c.remove("a")
except KeyError:
    print("missing")
@@expect
0 True
missing
```
