---
id: dl-ex-attention
title: Scaled dot-product attention
kind: write
difficulty: advanced
runtime: python-torch
lesson: dl-architectures
skills: dl-architectures
---
## Description
Implement `attention(Q, K, V, mask=None)` with tensors of shape `(tokens, d)`:

1. scores = `Q @ Kᵀ / √d` (d = last dimension of Q);
2. if `mask` (a boolean tensor `(tokens, tokens)`) is given, positions where it is `False` get `-inf` before the softmax;
3. weights = softmax over the last dimension;
4. return `(weights @ V, weights)`.

Then write `causal_mask(n)` returning the lower-triangular boolean mask that lets each token attend only to itself and earlier tokens (as in GPT-style models).

## Objective
Write the core operation of Transformers.

## Starter
```python
import torch

def attention(Q, K, V, mask=None):
    return V, torch.ones(Q.shape[0], K.shape[0])

def causal_mask(n):
    return torch.ones(n, n, dtype=torch.bool)
```

## Solution
```python
import torch

def attention(Q, K, V, mask=None):
    d = Q.shape[-1]
    scores = Q @ K.transpose(-2, -1) / d ** 0.5
    if mask is not None:
        scores = scores.masked_fill(~mask, float("-inf"))
    weights = torch.softmax(scores, dim=-1)
    return weights @ V, weights

def causal_mask(n):
    return torch.tril(torch.ones(n, n, dtype=torch.bool))
```

## Explanation
Dividing by √d keeps the scores in a range where softmax isn't saturated. Filling masked positions with −∞ makes their softmax weight exactly 0, so token *i* only mixes values from tokens ≤ *i* under the causal mask.

## Hints
1. `scores = Q @ K.transpose(-2, -1) / d ** 0.5`.
2. `scores.masked_fill(~mask, float("-inf"))` applies the mask.
3. `torch.tril(torch.ones(n, n, dtype=torch.bool))` is the causal mask.

## Tests
```test name="Attention weights"
@@append
Q = torch.tensor([[1.0, 0.0], [0.0, 1.0], [1.0, 1.0]])
K = Q.clone()
V = torch.tensor([[1.0, 0.0], [0.0, 2.0], [3.0, 3.0]])
out, w = attention(Q, K, V)
print([round(v, 3) for v in w[0].tolist()], [round(v, 3) for v in out[0].tolist()])
out, w = attention(Q, K, V, causal_mask(3))
print(causal_mask(3).int().tolist())
print([round(v, 3) for v in w[1].tolist()], [round(v, 3) for v in out[0].tolist()])
@@expect
[0.401, 0.198, 0.401] [1.604, 1.599]
[[1, 0, 0], [1, 1, 0], [1, 1, 1]]
[0.33, 0.67, 0.0] [1.0, 0.0]
```
