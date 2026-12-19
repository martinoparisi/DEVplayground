---
id: llm-ex-bpe
title: Byte-pair encoding
kind: write
difficulty: intermediate
runtime: python
lesson: llm-tokens
skills: llm-tokens
---
## Description
Implement BPE training and encoding:

- `train_bpe(corpus, merges)`: start each word as a list of characters, then repeat `merges` times: count adjacent pairs over all words (each word counted once per occurrence in the corpus), pick the most frequent pair (ties: the pair that comes first in alphabetical order of `a + " " + b`), merge it everywhere. Return the list of merged pairs as strings `"a+b"`.
- `encode(word, merge_list)`: apply the learned merges **in order** to a new word and return its tokens.

## Objective
Understand how tokenizers split text.

## Starter
```python
def train_bpe(corpus, merges):
    return []

def encode(word, merge_list):
    return list(word)
```

## Solution
```python
from collections import Counter

def merge_pair(symbols, a, b):
    out, i = [], 0
    while i < len(symbols):
        if i + 1 < len(symbols) and symbols[i] == a and symbols[i + 1] == b:
            out.append(a + b)
            i += 2
        else:
            out.append(symbols[i])
            i += 1
    return out

def train_bpe(corpus, merges):
    words = [list(w) for w in corpus]
    learned = []
    for _ in range(merges):
        pairs = Counter()
        for symbols in words:
            pairs.update(zip(symbols, symbols[1:]))
        if not pairs:
            break
        a, b = min(pairs, key=lambda p: (-pairs[p], p[0] + " " + p[1]))
        words = [merge_pair(s, a, b) for s in words]
        learned.append(f"{a}+{b}")
    return learned

def encode(word, merge_list):
    symbols = list(word)
    for item in merge_list:
        a, b = item.split("+")
        symbols = merge_pair(symbols, a, b)
    return symbols
```

## Explanation
Each round counts pairs and merges the winner everywhere. Encoding a new word replays the merges in the learned order, which is exactly how real BPE tokenizers turn text into vocabulary pieces.

## Hints
1. Count pairs with `Counter(zip(symbols, symbols[1:]))` over every word.
2. Choose with `min(pairs, key=lambda p: (-count, p[0] + " " + p[1]))` for the tie rule.
3. Write one `merge_pair` helper and use it in both functions.

## Tests
```test name="Merges and encoding"
@@append
corpus = ["low", "lower", "lowest", "newer", "wider", "new"]
merges = train_bpe(corpus, 4)
print(merges)
print(encode("slower", merges), encode("newest", merges))
@@expect
['e+r', 'l+o', 'lo+w', 'e+w']
['s', 'low', 'er'] ['n', 'ew', 'e', 's', 't']
```
