---
id: py2-ex-describe
title: Flexible parameters
kind: write
difficulty: intermediate
runtime: python
lesson: py2-params
skills: py2-functions
---
## Description
Write two functions:

- `describe(name, *tags, sep=", ", **details)` returns `name`, then — if there are tags — a space and the tags in brackets joined with `sep`, then ` key=value` for every detail, sorted by key. `describe("Tea", "hot", "drink", sep="/", price=2.5)` → `Tea [hot/drink] price=2.5`.
- `remember(item, seen=None)` appends `item` to `seen` (a new list when not given) and returns it. The starter has the classic mutable-default bug: fix it.

## Objective
Use *args, **kwargs, keyword-only parameters and safe defaults.

## Starter
```python
def describe(name, *tags, sep=", ", **details):
    return name


def remember(item, seen=[]):
    seen.append(item)
    return seen
```

## Solution
```python
def describe(name, *tags, sep=", ", **details):
    text = name
    if tags:
        text += " [" + sep.join(tags) + "]"
    for key in sorted(details):
        text += f" {key}={details[key]}"
    return text


def remember(item, seen=None):
    if seen is None:
        seen = []
    seen.append(item)
    return seen
```

## Explanation
`tags` is a tuple of the extra positional arguments and `details` a dict of the extra keyword arguments; `sep` comes after `*tags`, so it can only be passed by name. In `remember`, `None` marks "no list given" and a fresh list is created on every call instead of sharing one default list.

## Hints
1. `sep.join(tags)` joins the tags; only add the brackets when `tags` is not empty.
2. Loop over `sorted(details)` to get the keys in order.
3. `def remember(item, seen=None):` then `if seen is None: seen = []`.

## Tests
```test name="describe"
@@append
print(describe("Turin", "city", "food"))
print(describe("Ada", sep=" | ", role="engineer", born=1815))
print(describe("Tea", "hot", "drink", sep="/", price=2.5))
@@expect
Turin [city, food]
Ada born=1815 role=engineer
Tea [hot/drink] price=2.5
```
```test name="No shared default"
@@append
print(remember("a"), remember("b"), remember("c", ["x"]))
@@expect
['a'] ['b'] ['x', 'c']
```
```test name="sep is keyword-only" hidden
@@append
import inspect
print(inspect.signature(describe).parameters["sep"].kind.name, describe("X", "a", "b"))
@@expect
KEYWORD_ONLY X [a, b]
```
