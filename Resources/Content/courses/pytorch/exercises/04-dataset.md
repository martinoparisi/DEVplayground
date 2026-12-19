---
id: pt-ex-dataset
title: A custom Dataset
kind: write
difficulty: intermediate
runtime: python-torch
lesson: pt-data
skills: pt-data
---
## Description
Implement `WordLengths(Dataset)`: built from a list of words, each item is a pair `(features, label)` where

- `features` is a float tensor of shape `(2,)`: `[number of letters, number of vowels]` (vowels: a, e, i, o, u, case-insensitive);
- `label` is a float tensor of shape `(1,)`: `1.0` if the word has more than 5 letters, otherwise `0.0`.

Then write `batches(words, size)` returning the list of label sums for each batch of a non-shuffled `DataLoader`.

## Objective
Implement `__len__`/`__getitem__` and use a DataLoader.

## Starter
```python
import torch
from torch.utils.data import DataLoader, Dataset

class WordLengths(Dataset):
    def __init__(self, words):
        self.words = words

def batches(words, size):
    return []
```

## Solution
```python
import torch
from torch.utils.data import DataLoader, Dataset

class WordLengths(Dataset):
    def __init__(self, words):
        self.words = words

    def __len__(self):
        return len(self.words)

    def __getitem__(self, index):
        word = self.words[index]
        vowels = sum(c in "aeiou" for c in word.lower())
        features = torch.tensor([len(word), vowels], dtype=torch.float32)
        label = torch.tensor([1.0 if len(word) > 5 else 0.0])
        return features, label

def batches(words, size):
    loader = DataLoader(WordLengths(words), batch_size=size, shuffle=False)
    return [int(labels.sum().item()) for _, labels in loader]
```

## Explanation
A Dataset only needs to report its length and build one example on demand; the DataLoader stacks examples into batch tensors of shape `(batch, 2)` and `(batch, 1)`.

## Hints
1. `__len__` returns the number of words.
2. `__getitem__` builds `torch.tensor([len(word), vowels], dtype=torch.float32)` and the label tensor.
3. Iterate over `DataLoader(dataset, batch_size=size)` and sum each batch's labels.

## Tests
```test name="Items and batches"
@@append
data = WordLengths(["Python", "tensor", "AI", "gradient", "loss"])
features, label = data[0]
print(len(data), features.tolist(), label.tolist())
print(batches(["Python", "tensor", "AI", "gradient", "loss"], 2))
@@expect
5 [6.0, 1.0] [1.0]
[2, 1, 0]
```
