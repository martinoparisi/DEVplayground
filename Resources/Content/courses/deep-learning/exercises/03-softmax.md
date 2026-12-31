---
id: dl-ex-softmax
title: Stable softmax and cross-entropy
kind: write
difficulty: intermediate
runtime: python
lesson: dl-generalisation
skills: dl-neurons, dl-generalisation
---
## Description
Write:

- `softmax(logits)` — numerically stable (subtract the maximum before exponentiating), rounded to 4 decimals;
- `cross_entropy(logits, target)` — `−log(softmax[target])`, computed stably as `log(Σ exp(z − max)) − (z_target − max)`, rounded to 4 decimals;
- `accuracy(batch_logits, targets)` — fraction of rows whose largest logit is at the target index.

They must work for very large logits like `[1000, 999]` without overflow.

## Objective
Implement the output layer math used by every classifier.

## Starter
```python
import math

def softmax(logits):
    exps = [math.exp(z) for z in logits]
    return [e / sum(exps) for e in exps]

def cross_entropy(logits, target):
    return -math.log(softmax(logits)[target])

def accuracy(batch_logits, targets):
    return 0.0
```

## Solution
```python
import math

def softmax(logits):
    m = max(logits)
    exps = [math.exp(z - m) for z in logits]
    total = sum(exps)
    return [round(e / total, 4) for e in exps]

def cross_entropy(logits, target):
    m = max(logits)
    log_sum = math.log(sum(math.exp(z - m) for z in logits))
    return round(log_sum - (logits[target] - m), 4)

def accuracy(batch_logits, targets):
    hits = sum(max(range(len(row)), key=row.__getitem__) == t for row, t in zip(batch_logits, targets))
    return hits / len(targets)
```

## Explanation
Subtracting the maximum doesn't change softmax (it cancels in the ratio) but keeps `exp` from overflowing. The log-sum-exp form of cross-entropy avoids taking `log` of a number that rounded to 0.

## Hints
1. Subtract `max(logits)` from every logit before `math.exp`.
2. Cross-entropy: `log(sum(exp(z - m))) - (logits[target] - m)`.
3. For accuracy, find each row's arg-max index.

## Tests
```test name="Values"
@@append
print(softmax([2.0, 1.0, 0.1]), cross_entropy([2.0, 1.0, 0.1], 0))
print(softmax([1000, 999]), cross_entropy([1000, 999], 1))
print(accuracy([[2, 1, 0], [0, 3, 1], [1, 1.5, 4]], [0, 2, 2]))
@@expect
[0.659, 0.2424, 0.0986] 0.417
[0.7311, 0.2689] 1.3133
0.6666666666666666
```
