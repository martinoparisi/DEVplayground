---
id: py2-ex-leaderboard
title: Leaderboard with ties
kind: write
difficulty: intermediate
runtime: python
lesson: py2-idioms
skills: py2-idioms
---
## Description
Each input line contains a name and an integer score (blank lines are ignored). Print the leaderboard sorted by score (highest first) and, for equal scores, by name. Players with the same score share the same rank, and the next rank skips accordingly (`1, 1, 3`). Format: `1. Ada 92`.

## Objective
Sort with a composite key and number rows with enumerate.

## Starter
```python
import sys

entries = []
for line in sys.stdin:
    if line.strip():
        name, score = line.split()
        entries.append((name, int(score)))

# Print the leaderboard
for name, score in entries:
    print(name, score)
```

## Solution
```python
import sys

entries = []
for line in sys.stdin:
    if line.strip():
        name, score = line.split()
        entries.append((name, int(score)))

ranked = sorted(entries, key=lambda entry: (-entry[1], entry[0]))
rank = 0
previous = None
for position, (name, score) in enumerate(ranked, start=1):
    if score != previous:
        rank, previous = position, score
    print(f"{rank}. {name} {score}")
```

## Explanation
The key `(-score, name)` sorts scores from high to low and breaks ties alphabetically in one pass. `enumerate(..., start=1)` gives each row its position; the rank only changes when the score changes, which produces the `1, 1, 3` pattern used in sports.

## Hints
1. `sorted(entries, key=lambda e: (-e[1], e[0]))`.
2. Loop with `for position, (name, score) in enumerate(ranked, start=1)`.
3. Keep the previous score: when it changes, the rank becomes the current position.

## Tests
```test name="Ranking with a tie"
@@stdin
Linus 75
Ada 92

Grace 92
Bob 80
@@expect
1. Ada 92
1. Grace 92
3. Bob 80
4. Linus 75
```
```test name="Several ties" hidden
@@stdin
Zoe 10
Amy 10
Max 10
Kim 20
@@expect
1. Kim 20
2. Amy 10
2. Max 10
2. Zoe 10
```
