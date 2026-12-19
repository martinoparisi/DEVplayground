---
id: llm-ex-sampling
title: Temperature and top-k
kind: write
difficulty: intermediate
runtime: python
lesson: llm-sampling
skills: llm-sampling
---
## Description
`logits` maps tokens to scores. Write:

- `probabilities(logits, temperature=1.0, top_k=None)`: divide logits by the temperature, keep only the `top_k` highest (all if `None`; ties broken alphabetically), apply a stable softmax, and return a dict token → probability rounded to 3 decimals, sorted from most to least likely;
- `greedy(logits)`: the most likely token (ties alphabetically).

## Objective
Control randomness the way LLM APIs do.

## Starter
```python
def probabilities(logits, temperature=1.0, top_k=None):
    total = sum(logits.values())
    return {t: v / total for t, v in logits.items()}

def greedy(logits):
    return list(logits)[0]
```

## Solution
```python
import math

def probabilities(logits, temperature=1.0, top_k=None):
    scaled = {t: v / temperature for t, v in logits.items()}
    ranked = sorted(scaled.items(), key=lambda item: (-item[1], item[0]))
    if top_k is not None:
        ranked = ranked[:top_k]
    biggest = ranked[0][1]
    exps = [(t, math.exp(v - biggest)) for t, v in ranked]
    total = sum(e for _, e in exps)
    return {t: round(e / total, 3) for t, e in exps}

def greedy(logits):
    return min(logits, key=lambda t: (-logits[t], t))
```

## Explanation
Dividing by a temperature below 1 stretches the differences between logits, so softmax concentrates probability on the best tokens; above 1 it flattens them. Top-k simply removes the tail before normalising.

## Hints
1. Scale first: `v / temperature`.
2. Sort by `(-score, token)` and slice for top-k.
3. Subtract the maximum before `math.exp`, then normalise.

## Tests
```test name="Temperature and top-k"
@@append
logits = {"cat": 2.0, "dog": 1.0, "car": 0.5, "zebra": -1.0}
print(probabilities(logits))
print(probabilities(logits, temperature=0.5))
print(probabilities(logits, top_k=2), greedy(logits))
@@expect
{'cat': 0.609, 'dog': 0.224, 'car': 0.136, 'zebra': 0.03}
{'cat': 0.842, 'dog': 0.114, 'car': 0.042, 'zebra': 0.002}
{'cat': 0.731, 'dog': 0.269} cat
```
