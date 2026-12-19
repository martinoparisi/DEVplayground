## Tuples: fixed groups of values

A **tuple** is like a list that cannot be changed after it is created. Write it with parentheses (or just commas):

```python
point = (3, 4)
rgb = 255, 128, 0
print(point[0], len(rgb))
```

Use a tuple when the number and meaning of the parts are fixed — a coordinate `(x, y)`, a date `(2026, 11, 22)`, an RGB colour. Immutability is a feature: nobody can accidentally append a third coordinate.

```python error
point = (3, 4)
point[0] = 10
```

`TypeError: 'tuple' object does not support item assignment`.

## Unpacking

Tuples shine with **unpacking**: assigning each part to its own name. Functions use this to return several values at once:

```python
def min_max(values):
    return min(values), max(values)

low, high = min_max([7, 2, 9, 4])
print(f"range {low}–{high}")

for name, score in [("Ada", 92), ("Linus", 78)]:
    print(name, score)
```

A function "returning two values" actually returns one tuple, which the caller unpacks.

```quiz id=py-tup-q1 type=predict skill=py-collections
? What does this print?
~~~
def stats(a, b):
    return a + b, a * b

s, p = stats(3, 5)
both = stats(2, 2)
print(s, p, both)
~~~
= 8 15 (4, 4)
> Unpacking splits the tuple into two names; without unpacking you get the tuple itself.
```

## Sets: unique values

A **set** is an unordered collection with **no duplicates**. Create one with braces or `set()`:

```python
tags = {"python", "sql", "python", "git"}
print(len(tags))
visitors = ["ada", "bob", "ada", "cy", "bob"]
unique = set(visitors)
print(len(unique), "unique visitors")
```

> [!WARNING] `{}` is not an empty set
> `{}` creates an empty **dictionary**. Use `set()` for an empty set.

Because sets have no order, you cannot index them (`tags[0]` is an error), and printing them may show items in any order. Sort them when you need a stable order: `sorted(tags)`.

## Fast membership and set algebra

Checking `x in some_set` is very fast even for millions of items, because sets use hashing. Lists must scan item by item. Sets also support mathematical operations:

```python
python_devs = {"ada", "bob", "cy"}
sql_devs = {"bob", "dee"}
print(sorted(python_devs | sql_devs))   # union: in either
print(sorted(python_devs & sql_devs))   # intersection: in both
print(sorted(python_devs - sql_devs))   # difference: only in the first
print("dee" in sql_devs)
```

> [!PRACTICE] Typical uses
> Removing duplicates, "which customers bought both products?", "which required fields are missing?" (`required - provided`), and fast "have I seen this already?" checks in loops.

```quiz id=py-tup-q2 type=single skill=py-collections
? You store a calendar date as year, month, day and want to prevent accidental modification. Which type fits best?
+ A tuple `(2026, 11, 22)`
- A list `[2026, 11, 22]`
- A set `{2026, 11, 22}`
> A tuple has a fixed structure and cannot be modified. A set would lose order (and merge equal values).
```

```quiz id=py-tup-q3 type=predict skill=py-collections
? What does this print?
~~~
a = {1, 2, 3, 4}
b = {3, 4, 5}
print(len(a | b), sorted(a & b), sorted(b - a))
~~~
= 5 [3, 4] [5]
> Union has 1–5 (five values), the intersection is {3, 4}, and only 5 is in `b` but not `a`.
```

```quiz id=py-tup-q4 type=truefalse skill=py-collections
? `len(set([1, 1, 2, 2, 3]))` is 5.
= false
> Converting to a set removes duplicates, leaving {1, 2, 3}: length 3.
```

```exercise
py-ex-unique-words
```

> [!SUMMARY]
> - Tuples are immutable sequences for fixed groups; unpack them with `a, b = pair`.
> - Functions return several values as a tuple.
> - Sets store unique, unordered values; `set()` is the empty set.
> - Use `in` with sets for fast lookups and `| & -` for union, intersection and difference.
