---
id: ml-ex-knn
title: k-nearest neighbours from scratch
kind: write
difficulty: beginner
runtime: python
lesson: ml-basics
skills: ml-basics
---
## Description
Write `predict(train, point, k)` where `train` is a list of `((x, y), label)` pairs. Return the majority label among the `k` training examples closest to `point` (Euclidean distance). Ties in the vote are broken by choosing the label of the **single nearest** example among the tied labels.

Then write `accuracy(train, test, k)` returning the fraction (0–1, rounded to 2 decimals) of test examples predicted correctly.

## Objective
Implement a complete (tiny) classifier and evaluate it.

## Starter
```python
def predict(train, point, k):
    return train[0][1]

def accuracy(train, test, k):
    return 0.0
```

## Solution
```python
import math
from collections import Counter

def predict(train, point, k):
    nearest = sorted(train, key=lambda example: math.dist(point, example[0]))[:k]
    votes = Counter(label for _, label in nearest)
    best = max(votes.values())
    tied = {label for label, count in votes.items() if count == best}
    for _, label in nearest:          # nearest first: the closest tied label wins
        if label in tied:
            return label

def accuracy(train, test, k):
    correct = sum(predict(train, point, k) == label for point, label in test)
    return round(correct / len(test), 2)
```

## Explanation
Sorting by distance gives the neighbours in order, so walking them from the nearest finds the tie-breaking label. Accuracy compares predictions with known labels on data the model didn't see.

## Hints
1. `sorted(train, key=lambda e: math.dist(point, e[0]))[:k]`.
2. Count labels with `collections.Counter`.
3. For ties, return the first label (in nearest order) whose count equals the maximum.

## Tests
```test name="Predictions and accuracy"
@@append
train = [((1, 1), "a"), ((1, 2), "a"), ((2, 1), "a"), ((6, 6), "b"), ((7, 6), "b"), ((6, 7), "b"), ((4, 4), "c")]
print(predict(train, (1.5, 1.5), 3), predict(train, (6.5, 6.5), 3), predict(train, (4.2, 4.1), 1))
print(predict(train, (3.6, 3.6), 2))
test = [((0, 0), "a"), ((8, 8), "b"), ((4, 4.5), "c"), ((5, 5), "c")]
print(accuracy(train, test, 1), accuracy(train, test, 3))
@@expect
a b c
c
0.75 0.5
```
