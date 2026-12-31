## From loop to comprehension

Building a new list from an existing one is so common that Python has a compact syntax for it. Compare:

```python
numbers = [1, 2, 3, 4, 5, 6]

squares = []
for n in numbers:
    squares.append(n * n)
print(squares)

squares = [n * n for n in numbers]
print(squares)
```

Read a **list comprehension** left to right as a sentence: "*`n * n` for each `n` in `numbers`*". It produces a new list and does not change the original.

## Filtering

Add an `if` at the end to keep only some items:

```python
numbers = [5, 12, 7, 20, 3, 18]
big = [n for n in numbers if n > 10]
doubled_odds = [n * 2 for n in numbers if n % 2 == 1]
print(big, doubled_odds)
```

The general shape is `[expression for item in iterable if condition]`. The condition filters *which* items are used; the expression decides *what* goes in the new list.

```quiz id=py-comp-q1 type=predict skill=py-comprehensions
? What does this print?
~~~
words = ["sky", "ocean", "sun", "forest"]
print([w.upper() for w in words if len(w) > 3])
~~~
= ['OCEAN', 'FOREST']
> Only words longer than 3 characters pass the filter, then each is upper-cased. Printing a list shows strings in single quotes.
```

## Set and dict comprehensions

The same idea works with braces. A **set comprehension** removes duplicates; a **dict comprehension** builds key/value pairs:

```python
emails = ["ada@x.com", "bob@y.org", "cy@x.com"]
domains = {e.split("@")[1] for e in emails}
print(sorted(domains))

prices = {"coffee": 1.2, "tea": 1.0, "juice": 2.5}
with_vat = {item: round(p * 1.22, 2) for item, p in prices.items()}
print(with_vat)

lengths = {name: len(name) for name in ["Ada", "Grace"]}
print(lengths)
```

## Generator expressions

With parentheses instead of brackets you get a **generator expression**: it produces values one at a time instead of building a whole list. Pass it straight to functions like `sum`, `max` or `any`:

```python
numbers = range(1, 1_000_001)
print(sum(n * n for n in numbers if n % 3 == 0))
print(any(n > 999_999 for n in numbers))
```

This never stores a million squares in memory — each is computed, consumed and discarded.

## When not to use a comprehension

Comprehensions are for **building collections**. If you need several statements per item, side effects like printing, or nested conditions that need comments, a regular loop is clearer.

> [!MISTAKE] Comprehensions for side effects
> `[print(x) for x in items]` works but builds a useless list of `None`s and hides intent. Use `for x in items: print(x)`.

```quiz id=py-comp-q2 type=single skill=py-comprehensions
? Which comprehension builds `{1: 1, 2: 4, 3: 9}`?
- `[n: n * n for n in range(1, 4)]`
+ `{n: n * n for n in range(1, 4)}`
- `{n * n for n in range(1, 4)}`
- `(n, n * n for n in range(1, 4))`
> Dict comprehensions use braces with `key: value`. Braces without a colon make a set.
```

```quiz id=py-comp-q3 type=predict skill=py-comprehensions
? What does this print?
~~~
nums = [3, 8, 2, 9]
print(sum(n for n in nums if n % 2 == 0), max(n * 2 for n in nums))
~~~
= 10 18
> The even numbers are 8 and 2 (sum 10); doubling everything gives a maximum of 18.
```

```exercise
py-ex-refactor-loop
```

> [!SUMMARY]
> - `[expr for x in items if cond]` builds a list; `{…}` builds a set, `{k: v …}` a dict.
> - Comprehensions create new collections; the original is unchanged.
> - `(expr for x in items)` is a lazy generator — ideal inside `sum`, `max`, `any`, `all`.
> - Use a normal loop when you need multiple statements or side effects.
