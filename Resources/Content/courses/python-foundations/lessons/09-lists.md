## Many values in one place

A **list** stores an ordered sequence of values. Write it with square brackets and commas:

```python
temperatures = [18.5, 21.0, 19.2, 23.8]
names = ["Ada", "Grace", "Linus"]
mixed = [1, "two", 3.0, True]
empty = []
print(len(temperatures), names, empty)
```

`len()` returns the number of items. Lists can hold any types, but in practice a list usually holds items of the same kind.

## Indexing and slicing

Each item has a position, its **index**, starting at **0**. Negative indexes count from the end: `-1` is the last item.

```python
letters = ["a", "b", "c", "d", "e"]
print(letters[0], letters[2], letters[-1])
print(letters[1:4])
print(letters[:2], letters[3:])
print(letters[::2])
```

A **slice** `list[start:stop]` returns a new list from `start` up to but **not including** `stop`. Omitted bounds mean "from the beginning" or "to the end", and a third number is the step.

Accessing an index that does not exist raises `IndexError` — a classic off-by-one symptom:

```python error
letters = ["a", "b", "c"]
print(letters[3])
```

```quiz id=py-list-q1 type=predict skill=py-collections
? What does this print?
~~~
nums = [10, 20, 30, 40, 50]
print(nums[1], nums[-2], nums[1:3])
~~~
= 20 40 [20, 30]
> Index 1 is the second item; -2 is the second from the end; the slice stops before index 3.
```

## Changing lists

Lists are **mutable**: you can change them in place.

```python
cart = ["bread", "milk"]
cart.append("eggs")         # add at the end
cart.insert(0, "coffee")    # add at a position
cart[1] = "sourdough"       # replace an item
removed = cart.pop()        # remove and return the last item
cart.remove("milk")         # remove the first matching value
print(cart, removed)
print("coffee" in cart, "tea" in cart)
```

`in` tests membership. To process every item, loop directly over the list; use `enumerate` when you also need the index:

```python
tasks = ["write", "test", "ship"]
for position, task in enumerate(tasks, start=1):
    print(position, task)
```

## Sorting

`sorted(list)` returns a **new** sorted list; `list.sort()` sorts **in place** and returns `None`. Both accept `reverse=True` and a `key` function:

```python
scores = [72, 95, 58, 88]
print(sorted(scores))
print(scores)
scores.sort(reverse=True)
print(scores)
words = ["pear", "Fig", "apple"]
print(sorted(words, key=str.lower))
```

> [!MISTAKE] `x = x.sort()`
> `sort()` modifies the list and returns `None`, so assigning its result replaces your list with `None`. Use either `x.sort()` alone or `x = sorted(x)`.

## Aliasing: two names, one list

Assignment never copies a list; it makes a second name for the **same** list. Changes through either name are visible through both:

```python
original = [1, 2, 3]
alias = original
alias.append(4)
print(original)

copy = original.copy()   # or original[:]
copy.append(5)
print(original, copy)
```

```quiz id=py-list-q2 type=predict skill=py-collections
? What does this print?
~~~
a = [1, 2]
b = a
b += [3]
c = a[:]
c.append(4)
print(a, len(c))
~~~
= [1, 2, 3] 4
> `b` is the same list as `a`, so `+=` changes both. `c` is a copy, so appending to it leaves `a` alone; `c` has 4 items.
```

## Useful built-ins

`sum`, `min`, `max` work on lists of numbers; combine them for quick statistics:

```python
grades = [7, 9, 6, 10, 8]
print(sum(grades) / len(grades), min(grades), max(grades))
```

```quiz id=py-list-q3 type=single skill=py-collections
? `items = ["x", "y", "z"]`. Which expression gives `["y", "z"]`?
- `items[1:2]`
+ `items[1:]`
- `items[-1:]`
- `items[2:]`
> `items[1:]` starts at index 1 and runs to the end.
```

```exercise
py-ex-list-stats
```

> [!SUMMARY]
> - Lists are ordered, mutable sequences: `[a, b, c]`, indexed from 0, `-1` is the last item.
> - Slices `lst[start:stop:step]` return new lists and exclude `stop`.
> - `append`, `insert`, `pop`, `remove`, `in`, `enumerate` cover most daily work.
> - `sorted()` returns a new list; `.sort()` sorts in place and returns `None`.
> - `b = a` shares one list; copy with `a.copy()` or `a[:]`.
