---
id: py2-ex-count-calls
title: A call-counting decorator
kind: write
difficulty: intermediate
runtime: python
lesson: py2-decorators
skills: py2-decorators
---
## Description
Write a decorator `count_calls` that counts how many times the decorated function is called. The count is stored in an attribute `calls` of the decorated function (starting at 0). The decorated function must accept any arguments, return the original result, and keep the original `__name__` and docstring. Each decorated function has its own counter.

## Objective
Write a decorator that wraps any function and keeps its identity.

## Checks
- require `functools.wraps` Preserve the original function's metadata with `functools.wraps`.

## Starter
```python
import functools


def count_calls(func):
    """Decorator: count the calls of func in the attribute `calls`."""
    return func
```

## Solution
```python
import functools


def count_calls(func):
    """Decorator: count the calls of func in the attribute `calls`."""
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        wrapper.calls += 1
        return func(*args, **kwargs)

    wrapper.calls = 0
    return wrapper
```

## Explanation
Functions are objects, so the wrapper can carry its own `calls` attribute. Each `@count_calls` creates a new `wrapper`, hence a separate counter. `*args, **kwargs` forwards any arguments unchanged, and `functools.wraps` copies `__name__` and `__doc__` from the original.

## Hints
1. Define `wrapper(*args, **kwargs)` inside `count_calls` and return it.
2. Set `wrapper.calls = 0` before returning; inside, `wrapper.calls += 1`.
3. Decorate `wrapper` with `@functools.wraps(func)`.

## Tests
```test name="Counts and keeps the name"
@@append
@count_calls
def greet(name):
    """Say hello."""
    return f"Hi {name}"

print(greet("Ada"), greet("Bob"), greet.calls)
print(greet.__name__, greet.__doc__)
@@expect
Hi Ada Hi Bob 2
greet Say hello.
```
```test name="Separate counters"
@@append
@count_calls
def a():
    pass

@count_calls
def b():
    pass

a(); a(); b()
print(a.calls, b.calls)
@@expect
2 1
```
```test name="Any arguments" hidden
@@append
@count_calls
def power(base, exp=2):
    return base ** exp

print(power(3), power(2, exp=10), power.calls)
@@expect
9 1024 2
```
