---
id: pt-ex-tensors
title: Batch statistics with tensors
kind: write
difficulty: beginner
runtime: python-torch
lesson: pt-tensors
skills: pt-tensors
---
## Description
Write `summarize(batch)` for a 2-D tensor of shape `(examples, features)`. Return a tuple of Python lists (rounded to 2 decimals):

1. the mean of each feature (column);
2. the index of the example (row) with the largest sum;
3. the batch normalised so that each feature has mean 0 (subtract the column means), flattened row by row.

## Objective
Reduce along dimensions and broadcast with tensors.

## Starter
```python
import torch

def summarize(batch):
    return batch.tolist(), 0, []
```

## Solution
```python
import torch

def summarize(batch):
    batch = batch.float()
    means = batch.mean(dim=0)
    best = int(batch.sum(dim=1).argmax())
    centered = (batch - means).flatten()
    return [round(v, 2) for v in means.tolist()], best, [round(v, 2) for v in centered.tolist()]
```

## Explanation
`mean(dim=0)` collapses the examples, leaving one value per feature; subtracting it broadcasts across rows. `sum(dim=1).argmax()` finds the row with the largest total.

## Hints
1. `batch.mean(dim=0)` for the feature means.
2. `batch.sum(dim=1).argmax()` for the best example.
3. `(batch - means).flatten().tolist()` then round.

## Tests
```test name="Summary"
@@append
print(summarize(torch.tensor([[1.0, 10.0], [3.0, 20.0], [5.0, 0.0]])))
@@expect
([3.0, 10.0], 1, [-2.0, 0.0, 0.0, 10.0, 2.0, -10.0])
```
