---
id: py-ex-unique-words
title: Distinct words
kind: write
difficulty: beginner
runtime: python
lesson: py-tuples-sets
skills: py-collections, py-strings
---
## Description
Read a line of words separated by spaces. Words are the same regardless of case (`The` and `the` count once).

Print the number of distinct words, then the distinct words in lowercase, sorted alphabetically and separated by `, `.

```text
the cat and The hat
```
→
```text
4
and, cat, hat, the
```

## Objective
Use a set to remove duplicates.

## Starter
```python
words = input().split()
# Count and list the distinct words (case-insensitive).
```

## Solution
```python
words = input().split()
distinct = {w.lower() for w in words}
print(len(distinct))
print(", ".join(sorted(distinct)))
```

## Explanation
Lowercasing before adding to the set makes `The` and `the` identical. Sets are unordered, so `sorted` gives the required stable order.

## Hints
1. A set keeps only one copy of each value.
2. Lowercase each word before adding it: `w.lower()`.
3. `", ".join(sorted(distinct))` prints them alphabetically.

## Tests
```test name="Mixed case"
@@stdin
the cat and The hat
@@expect
4
and, cat, hat, the
```
```test name="All the same"
@@stdin
Hello hello HELLO
@@expect
1
hello
```
