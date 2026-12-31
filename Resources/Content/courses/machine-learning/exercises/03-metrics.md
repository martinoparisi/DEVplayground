---
id: ml-ex-metrics
title: Classification metrics
kind: write
difficulty: beginner
runtime: python
lesson: ml-evaluation
skills: ml-evaluation
---
## Description
Write `report(actual, predicted, positive)` returning a dictionary with `tp`, `fp`, `fn`, `tn`, and `accuracy`, `precision`, `recall`, `f1` rounded to 3 decimals. When a ratio would divide by zero, use `0.0`.

## Objective
Compute the confusion matrix and derived metrics correctly, including edge cases.

## Starter
```python
def report(actual, predicted, positive):
    correct = sum(a == p for a, p in zip(actual, predicted))
    return {"accuracy": correct / len(actual)}
```

## Solution
```python
def report(actual, predicted, positive):
    pairs = list(zip(actual, predicted))
    tp = sum(a == positive and p == positive for a, p in pairs)
    fp = sum(a != positive and p == positive for a, p in pairs)
    fn = sum(a == positive and p != positive for a, p in pairs)
    tn = len(pairs) - tp - fp - fn

    def ratio(n, d):
        return round(n / d, 3) if d else 0.0

    precision, recall = ratio(tp, tp + fp), ratio(tp, tp + fn)
    f1 = ratio(2 * precision * recall, precision + recall)
    return {"tp": tp, "fp": fp, "fn": fn, "tn": tn, "accuracy": ratio(tp + tn, len(pairs)),
            "precision": precision, "recall": recall, "f1": f1}
```

## Explanation
Each cell of the confusion matrix counts one combination of actual and predicted class. A model that never predicts the positive class has undefined precision — returning 0 makes that failure visible instead of crashing.

## Hints
1. Count TP, FP and FN with generator expressions over `zip(actual, predicted)`.
2. Write a helper that returns 0.0 when the denominator is 0.
3. F1 = 2·P·R / (P + R).

## Tests
```test name="Spam example"
@@append
actual = ["spam", "ham", "spam", "ham", "ham", "spam", "ham", "ham", "spam", "ham"]
predicted = ["spam", "ham", "ham", "ham", "spam", "spam", "ham", "ham", "ham", "ham"]
print(report(actual, predicted, "spam"))
@@expect
{'tp': 2, 'fp': 1, 'fn': 2, 'tn': 5, 'accuracy': 0.7, 'precision': 0.667, 'recall': 0.5, 'f1': 0.572}
```
```test name="Never predicts positive" hidden
@@append
print(report([1, 0, 0, 1], [0, 0, 0, 0], 1))
@@expect
{'tp': 0, 'fp': 0, 'fn': 2, 'tn': 2, 'accuracy': 0.5, 'precision': 0.0, 'recall': 0.0, 'f1': 0.0}
```
