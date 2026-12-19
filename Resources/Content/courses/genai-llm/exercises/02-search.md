---
id: llm-ex-search
title: Cosine similarity search
kind: write
difficulty: beginner
runtime: python
lesson: llm-embeddings
skills: llm-embeddings
---
## Description
`embeddings` maps document ids to vectors (lists of floats). Write:

- `cosine(a, b)` — cosine similarity (return 0.0 if either vector has zero length);
- `search(query, embeddings, k)` — the ids of the `k` most similar documents with their scores rounded to 3 decimals, as a list of `(id, score)`, best first (ties by id).

## Objective
Implement the core of a vector search.

## Starter
```python
def cosine(a, b):
    return sum(x * y for x, y in zip(a, b))

def search(query, embeddings, k):
    return list(embeddings)[:k]
```

## Solution
```python
import math

def cosine(a, b):
    na = math.sqrt(sum(x * x for x in a))
    nb = math.sqrt(sum(y * y for y in b))
    if na == 0 or nb == 0:
        return 0.0
    return sum(x * y for x, y in zip(a, b)) / (na * nb)

def search(query, embeddings, k):
    scored = [(doc, round(cosine(query, vector), 3)) for doc, vector in embeddings.items()]
    scored.sort(key=lambda item: (-item[1], item[0]))
    return scored[:k]
```

## Explanation
Normalising by the vector lengths makes the score depend only on direction, not magnitude — so a long document isn't favoured just for having bigger numbers.

## Hints
1. Divide the dot product by the product of the two norms.
2. Guard against zero-length vectors.
3. Sort by `(-score, id)` and take the first `k`.

## Tests
```test name="Ranking"
@@append
embeddings = {"cats": [0.9, 0.1, 0.0], "dogs": [0.85, 0.15, 0.05], "cars": [0.0, 0.2, 0.95], "empty": [0, 0, 0]}
print(search([1.0, 0.1, 0.0], embeddings, 2))
print(search([0.0, 0.0, 1.0], embeddings, 3))
print(round(cosine([1, 2], [-1, -2]), 3))
@@expect
[('cats', 1.0), ('dogs', 0.996)]
[('cars', 0.979), ('dogs', 0.058), ('cats', 0.0)]
-1.0
```
