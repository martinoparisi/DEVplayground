---
id: py2-ex-anagrams
title: Anagram groups
kind: write
difficulty: intermediate
runtime: python
lesson: py2-collections
skills: py2-stdlib
---
## Description
Read words from standard input (lower-case them; ignore repeats). Print every group of **anagrams** with at least two different words — words with the same letters in a different order — one group per line, words sorted alphabetically and separated by spaces. Order the groups by size (largest first), then by their first word.

Finally print the most common letter across all input words (repeats included) as `most common letter: e (5)`; on a tie, choose the alphabetically first letter.

## Objective
Group with defaultdict and count with Counter.

## Checks
- require `defaultdict|Counter` Use the `collections` module.

## Starter
```python
import sys

words = sys.stdin.read().lower().split()
# Group the anagrams and count the letters
```

## Solution
```python
import sys
from collections import Counter, defaultdict

words = sys.stdin.read().lower().split()
groups = defaultdict(set)
for word in words:
    groups["".join(sorted(word))].add(word)

anagram_groups = [sorted(group) for group in groups.values() if len(group) > 1]
for group in sorted(anagram_groups, key=lambda g: (-len(g), g[0])):
    print(" ".join(group))

letters = Counter(c for word in words for c in word if c.isalpha())
letter, count = min(letters.items(), key=lambda item: (-item[1], item[0]))
print(f"most common letter: {letter} ({count})")
```

## Explanation
Two words are anagrams exactly when their sorted letters are equal, so `"".join(sorted(word))` is a perfect grouping key. A `defaultdict(set)` creates each group on first use and ignores repeated words. `Counter` counts letters; taking the minimum of `(-count, letter)` picks the highest count and breaks ties alphabetically.

## Hints
1. Key for each word: `"".join(sorted(word))`.
2. `groups = defaultdict(set)` then `groups[key].add(word)`; keep groups with `len(group) > 1`.
3. Sort groups with `key=lambda g: (-len(g), g[0])`; for the letter use `min(counts.items(), key=lambda kv: (-kv[1], kv[0]))`.

## Tests
```test name="Groups and letters"
@@stdin
Listen silent enlist inlets google tinsel banana
Stone notes onset tones
@@expect
enlist inlets listen silent tinsel
notes onset stone tones
most common letter: n (11)
```
```test name="Ties and repeats" hidden
@@stdin
act cat tac act dog god
@@expect
act cat tac
dog god
most common letter: a (4)
```
