---
id: dl-ex-perceptron
title: Train a perceptron
kind: write
difficulty: beginner
runtime: python
lesson: dl-neurons
skills: dl-neurons
---
## Description
Implement the perceptron learning rule. `train(data, epochs, lr)` receives `data` as a list of `(inputs, label)` with labels 0 or 1, starts with all weights and the bias at 0, and for each example in order:

1. predicts `1 if w·x + b > 0 else 0`;
2. updates `w += lr * (label - prediction) * x` (each weight) and `b += lr * (label - prediction)`.

Return `(weights, bias)` after the given number of epochs. Also write `predict(weights, bias, inputs)`.

## Objective
Implement a single neuron and its learning rule.

## Starter
```python
def predict(weights, bias, inputs):
    return 0

def train(data, epochs, lr):
    return [0.0] * len(data[0][0]), 0.0
```

## Solution
```python
def predict(weights, bias, inputs):
    return 1 if sum(w * x for w, x in zip(weights, inputs)) + bias > 0 else 0

def train(data, epochs, lr):
    weights = [0.0] * len(data[0][0])
    bias = 0.0
    for _ in range(epochs):
        for inputs, label in data:
            error = label - predict(weights, bias, inputs)
            weights = [w + lr * error * x for w, x in zip(weights, inputs)]
            bias += lr * error
    return weights, bias
```

## Explanation
When the prediction is right, `error` is 0 and nothing changes; when it's wrong, the weights move towards (or away from) the input. For linearly separable data such as AND/OR the rule converges.

## Hints
1. `predict` computes the weighted sum plus bias and thresholds at 0.
2. `error = label - prediction` is -1, 0 or 1.
3. Update every weight with `lr * error * x`, then the bias.

## Tests
```test name="Learns AND and OR"
@@append
AND = [([0, 0], 0), ([0, 1], 0), ([1, 0], 0), ([1, 1], 1)]
OR = [([0, 0], 0), ([0, 1], 1), ([1, 0], 1), ([1, 1], 1)]
for name, data in [("AND", AND), ("OR", OR)]:
    w, b = train(data, 10, 0.1)
    print(name, [predict(w, b, x) for x, _ in data])
@@expect
AND [0, 0, 0, 1]
OR [0, 1, 1, 1]
```
```test name="Exact weights" hidden
@@append
w, b = train([([0, 0], 0), ([0, 1], 0), ([1, 0], 0), ([1, 1], 1)], 10, 0.1)
print([round(v, 2) for v in w], round(b, 2))
@@expect
[0.2, 0.1] -0.2
```
