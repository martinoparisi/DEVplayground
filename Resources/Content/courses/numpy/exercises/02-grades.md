---
id: np-ex-grades
title: Filter with masks
kind: write
difficulty: intermediate
runtime: python-data
lesson: np-indexing
skills: np-indexing
---
## Description
`scores` is a 2-D array: one row per student, one column per exam. Write `analyse(names, scores)` returning a tuple:

1. the list of names of students whose **every** exam is at least 60;
2. the number of individual exam scores below 60;
3. the scores array with every value below 60 raised to 60 (a **copy** — the original must not change).

## Objective
Use comparisons, `all(axis=…)`, masks and copies.

## Starter
```python
import numpy as np

def analyse(names, scores):
    return names, 0, scores
```

## Solution
```python
import numpy as np

def analyse(names, scores):
    names = np.asarray(names)
    passed_all = (scores >= 60).all(axis=1)
    failing = int((scores < 60).sum())
    raised = scores.copy()
    raised[raised < 60] = 60
    return names[passed_all].tolist(), failing, raised
```

## Explanation
`(scores >= 60).all(axis=1)` gives one boolean per student (row); using it as a mask on the names selects the passing students. Summing a boolean mask counts the `True` values. Assigning through a mask on a copy leaves the original untouched.

## Hints
1. `(scores >= 60).all(axis=1)` checks every exam of each row.
2. `(scores < 60).sum()` counts failing scores.
3. Copy first, then `raised[raised < 60] = 60`.

## Tests
```test name="Analysis"
@@append
scores = np.array([[70, 55, 90], [60, 61, 62], [40, 80, 59], [95, 99, 100]])
passed, failing, raised = analyse(["ada", "bob", "cy", "dee"], scores)
print(passed, failing)
print(raised.tolist())
print(scores[0, 1], scores[2, 0])
@@expect
['bob', 'dee'] 3
[[70, 60, 90], [60, 61, 62], [60, 80, 60], [95, 99, 100]]
55 40
```
