## Looking things up by key

Lists find items by position. Often you want to find them by **name** instead: the price of "coffee", the phone number of "Ada", the score of player 7. A **dictionary** (`dict`) maps **keys** to **values**:

```python
prices = {"coffee": 1.20, "croissant": 1.50, "juice": 2.80}
print(prices["coffee"])
prices["tea"] = 1.10          # add a new key
prices["coffee"] = 1.30       # update an existing key
del prices["juice"]           # remove a key
print(prices)
print(len(prices), "items")
```

Keys must be **unique** and **hashable** (strings, numbers and tuples are; lists are not). Values can be anything, including lists and other dicts. Since Python 3.7 dictionaries keep keys in insertion order.

## Missing keys

Reading a key that does not exist raises `KeyError`:

```python error
stock = {"apples": 3}
print(stock["pears"])
```

Check first with `in`, or use `.get(key, default)`, which returns the default instead of failing:

```python
stock = {"apples": 3}
print("pears" in stock)
print(stock.get("pears", 0))
print(stock.get("apples", 0))
```

```quiz id=py-dict-q1 type=predict skill=py-dicts
? What does this print?
~~~
ages = {"ada": 36, "linus": 21}
ages["ada"] += 1
ages["grace"] = 85
print(len(ages), ages.get("bob"), ages["ada"])
~~~
= 3 None 37
> `+=` updates an existing key, assigning a new key adds it, and `.get` without a default returns `None` for a missing key.
```

## Iterating

Looping over a dict gives its **keys**. Use `.values()` for values and `.items()` for key/value pairs, which you can unpack:

```python
scores = {"Ada": 92, "Grace": 88, "Linus": 79}
for name in scores:
    print(name, end=" ")
print()
print(sum(scores.values()) / len(scores))
for name, score in scores.items():
    print(f"{name:<6} {score}")
```

## The counting pattern

Counting how often things occur is one of the most common uses of a dictionary:

```python
text = "the cat and the hat and the bat"
counts = {}
for word in text.split():
    counts[word] = counts.get(word, 0) + 1
print(counts)

best = max(counts, key=counts.get)
print("Most common:", best, counts[best])
```

`counts.get(word, 0) + 1` reads the current count (or 0 the first time) and stores it plus one. `max(counts, key=counts.get)` finds the key with the largest value.

> [!TIP] Batteries included
> The standard library has `collections.Counter`, which does exactly this: `Counter(text.split()).most_common(1)`. Writing the loop yourself first teaches you what it does.

## Nested data

Real data is usually a mix of dicts and lists — exactly the shape of JSON you'll receive from web APIs:

```python
user = {
    "name": "Ada",
    "languages": ["python", "sql"],
    "address": {"city": "London", "zip": "N1"},
}
print(user["address"]["city"])
print(len(user["languages"]))
user["languages"].append("git")
print(user["languages"])
```

```quiz id=py-dict-q2 type=single skill=py-dicts
? What does `for x in {"a": 1, "b": 2}:` bind `x` to?
+ The keys `"a"` and `"b"`
- The values `1` and `2`
- Pairs like `("a", 1)`
> Iterating a dict yields keys. Use `.items()` for pairs and `.values()` for values.
```

```quiz id=py-dict-q3 type=multiple skill=py-dicts
? Which can be dictionary keys? Select all that apply.
+ `"email"`
+ `42`
+ `(3, 4)`
- `[3, 4]`
> Keys must be hashable (immutable). Lists can change, so they cannot be keys; tuples of immutable values can.
```

```exercise
py-ex-word-count
```

> [!SUMMARY]
> - A dict maps unique, hashable keys to values: `d[key]`, `d[key] = value`, `del d[key]`.
> - Missing keys raise `KeyError`; use `in` or `.get(key, default)`.
> - Loop with `.keys()`, `.values()`, `.items()`.
> - `d[k] = d.get(k, 0) + 1` is the counting pattern.
