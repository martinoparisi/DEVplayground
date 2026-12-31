## Unpacking

Python can assign several names at once from any iterable. It is how functions "return several values" and how you swap variables:

```python
point = (3, 4)
x, y = point
print(x, y)

x, y = y, x
print(x, y)

name, (lat, lon) = "Turin", (45.07, 7.69)
print(name, lat, lon)
```

A starred name collects "everything else" into a list:

```python
first, *middle, last = [10, 20, 30, 40, 50]
print(first, middle, last)

head, *tail = "abc"
print(head, tail)
```

The number of names must match, otherwise Python raises `ValueError: too many values to unpack`.

## enumerate and zip

Instead of indexing with `range(len(...))`, ask for what you actually need:

```python
names = ["Ada", "Grace", "Linus"]
scores = [92, 88, 75]

for position, name in enumerate(names, start=1):
    print(position, name)

for name, score in zip(names, scores):
    print(f"{name}: {score}")

print(dict(zip(names, scores)))
```

`zip` stops at the shortest input. Pass `strict=True` when the inputs *must* have the same length — a mismatch then raises an error instead of silently dropping data.

```quiz id=py2-idioms-q1 type=predict skill=py2-idioms
? What does this print?
~~~
letters = "abcd"
numbers = [1, 2, 3]
print(list(zip(letters, numbers)))
~~~
= [('a', 1), ('b', 2), ('c', 3)]
> `zip` pairs items position by position and stops when the shorter input (the list of three numbers) runs out.
```

## Sorting with key functions

`sorted()` returns a new sorted list; `list.sort()` sorts in place. Both accept a `key` function that turns each item into the value to compare:

```python
words = ["banana", "Kiwi", "apple", "fig"]
print(sorted(words))
print(sorted(words, key=str.lower))
print(sorted(words, key=len, reverse=True))

people = [("Ada", 36), ("Grace", 85), ("Linus", 28)]
print(sorted(people, key=lambda person: person[1]))
```

A **lambda** is a tiny anonymous function: `lambda person: person[1]` is the same as a `def` that returns `person[1]`. To sort by several criteria, return a tuple — tuples compare item by item:

```python
students = [("Ada", 3, 92), ("Bob", 2, 92), ("Cy", 3, 75)]
by_score_then_name = sorted(students, key=lambda s: (-s[2], s[0]))
print(by_score_then_name)
```

The minus sign sorts scores from high to low while names stay alphabetical.

> [!MISTAKE] `sorted` vs `.sort()`
> `result = items.sort()` sets `result` to `None`: `.sort()` changes the list and returns nothing. Use `sorted(items)` when you need the sorted copy.

## any, all, min and max with key

```python
temps = [18.5, 22.1, 30.4, 25.0]
print(any(t > 30 for t in temps), all(t > 10 for t in temps))

cities = {"Turin": 0.85, "Rome": 2.75, "Milan": 1.35}
print(max(cities, key=cities.get))
print(min(cities.items(), key=lambda item: item[1]))
```

```quiz id=py2-idioms-q2 type=predict skill=py2-idioms
? What does this print?
~~~
first, *rest = sorted([5, 1, 4], reverse=True)
print(first, rest)
~~~
= 5 [4, 1]
> The list is sorted from high to low, then unpacked: `first` takes 5 and `rest` collects the other two items into a list.
```

```quiz id=py2-idioms-q3 type=single skill=py2-idioms
? Which expression gives the longest word in `words`?
- `max(words)`
+ `max(words, key=len)`
- `sorted(words)[-1]`
- `len(max(words))`
> Without `key`, strings compare alphabetically. `key=len` compares by length.
```

```exercise
py2-ex-leaderboard
```

> [!SUMMARY]
> - Unpacking assigns several names at once; `*rest` collects the remainder.
> - `enumerate` gives positions, `zip` walks several sequences together.
> - `key=` customises `sorted`, `min`, `max`; return a tuple to sort by several criteria.
> - `any` and `all` with a generator expression answer yes/no questions about a collection.
