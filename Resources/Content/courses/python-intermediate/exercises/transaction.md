---
id: py2-ex-transaction
title: An all-or-nothing transaction
kind: write
difficulty: advanced
runtime: python
lesson: py2-context
skills: py2-robust
---
## Description
Write a context manager `transaction(items)` for a list:

- inside the `with` block the code changes `items` freely;
- if the block finishes normally, the changes stay;
- if an exception escapes, `items` is restored **in place** (same list object) to its content before the block, and a `TransactionError` is raised with the message `transaction failed: <original message>` and the original exception as its cause (`raise … from …`).

## Objective
Write a context manager with contextlib and chain exceptions.

## Checks
- require `from err|from exc|from e\b` Chain the original exception with `raise … from …`.

## Starter
```python
from contextlib import contextmanager


class TransactionError(Exception):
    pass


@contextmanager
def transaction(items):
    yield items
```

## Solution
```python
from contextlib import contextmanager


class TransactionError(Exception):
    pass


@contextmanager
def transaction(items):
    snapshot = list(items)
    try:
        yield items
    except Exception as err:
        items[:] = snapshot
        raise TransactionError(f"transaction failed: {err}") from err
```

## Explanation
The copy taken before `yield` is the restore point. An exception raised in the `with` block reappears at the `yield`, where the `except` clause restores the list with slice assignment — `items[:] = …` changes the existing list, so every reference to it sees the rollback — and raises a domain error that keeps the original as its cause.

## Hints
1. Take `snapshot = list(items)` before `yield`.
2. Wrap the `yield` in `try:` / `except Exception as err:`.
3. Restore with `items[:] = snapshot`, then `raise TransactionError(f"transaction failed: {err}") from err`.

## Tests
```test name="Commit and rollback"
@@append
cart = ["tea"]
with transaction(cart):
    cart.append("cake")
print(cart)
try:
    with transaction(cart):
        cart.append("pizza")
        cart.remove("coffee")
except TransactionError as err:
    print("rolled back:", cart, "|", err, "|", type(err.__cause__).__name__)
@@expect
['tea', 'cake']
rolled back: ['tea', 'cake'] | transaction failed: list.remove(x): x not in list | ValueError
```
```test name="Same list object" hidden
@@append
cart = [1, 2, 3]
alias = cart
try:
    with transaction(cart):
        cart.clear()
        raise KeyError("boom")
except TransactionError:
    pass
print(alias is cart, alias)
@@expect
True [1, 2, 3]
```
