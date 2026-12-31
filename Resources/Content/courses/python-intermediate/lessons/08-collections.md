## Counter: counting made easy

Counting things is so common that `collections.Counter` exists just for it. It is a dict that maps items to how many times they appear:

```python
from collections import Counter

words = "the cat and the hat and the bat".split()
counts = Counter(words)
print(counts["the"], counts["dog"])
print(counts.most_common(2))

letters = Counter("mississippi")
print(letters)
```

Missing items count as 0 instead of raising `KeyError`. Counters can also be added and subtracted:

```python
from collections import Counter

monday = Counter(apples=3, pears=1)
tuesday = Counter(apples=1, kiwis=4)
print(monday + tuesday)
print((monday + tuesday).total())
```

## defaultdict: grouping without checks

A `defaultdict` creates a value on the fly the first time a missing key is accessed. With `list` as the factory, grouping becomes a one-liner per item:

```python
from collections import defaultdict

orders = [("Ada", "tea"), ("Bob", "coffee"), ("Ada", "cake"), ("Cy", "tea")]
by_customer = defaultdict(list)
for customer, item in orders:
    by_customer[customer].append(item)
print(dict(by_customer))

by_item = defaultdict(set)
for customer, item in orders:
    by_item[item].add(customer)
print(sorted(by_item["tea"]))
```

Without it you would write `if customer not in groups: groups[customer] = []` before every append.

```quiz id=py2-coll-q1 type=predict skill=py2-stdlib
? What does this print?
~~~
from collections import Counter
c = Counter("banana")
print(c.most_common(1), c["z"])
~~~
= [('a', 3)] 0
> `'a'` appears three times; asking for a missing item returns 0.
```

## deque: a fast double-ended queue

Removing from the front of a list is slow (every other item shifts). A `deque` adds and removes at both ends in constant time — perfect for queues. With `maxlen` it keeps only the latest items:

```python
from collections import deque

queue = deque(["Ada", "Bob"])
queue.append("Cy")
print(queue.popleft(), list(queue))

last_three = deque(maxlen=3)
for reading in [10, 12, 11, 15, 14]:
    last_three.append(reading)
    print(round(sum(last_three) / len(last_three), 1), end=" ")
print()
```

The second part is a **moving average**: once full, adding a reading drops the oldest one automatically.

## namedtuple

A `namedtuple` is a tuple whose fields also have names — lightweight records that unpack like tuples:

```python
from collections import namedtuple

City = namedtuple("City", "name country population")
turin = City("Turin", "Italy", 841_600)
print(turin.name, turin[2])
name, country, _ = turin
print(f"{name} is in {country}")
```

> [!TIP] namedtuple or dataclass?
> Use `namedtuple` for small immutable records that should behave like tuples. Prefer a `dataclass` when you need defaults, methods, validation or mutability.

```quiz id=py2-coll-q2 type=single skill=py2-stdlib
? You need to keep only the 100 most recent log lines. Which structure fits best?
- `list` with `pop(0)`
- `Counter`
+ `deque(maxlen=100)`
- `defaultdict(list)`
> A bounded deque discards the oldest item automatically and both ends are O(1).
```

```quiz id=py2-coll-q3 type=truefalse skill=py2-stdlib
? `defaultdict(int)` returns 0 for missing keys and stores that key.
= true
> Accessing a missing key calls `int()` (which returns 0) and inserts the result, which is why `d[key] += 1` just works.
```

```exercise
py2-ex-anagrams
```

> [!SUMMARY]
> - `Counter` counts items; `most_common(n)` gives the top ones.
> - `defaultdict(factory)` creates missing values automatically — great for grouping.
> - `deque` is a fast queue; `maxlen` keeps a sliding window.
> - `namedtuple` gives tuples readable field names.
