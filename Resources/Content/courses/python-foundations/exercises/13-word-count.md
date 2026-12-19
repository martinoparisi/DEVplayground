---
id: py-ex-word-count
title: Word frequencies
kind: write
difficulty: intermediate
runtime: python
lesson: py-dicts
skills: py-dicts, py-strings, py-loops
---
## Description
Read one line of text and print how many times each word occurs, **in the order each word first appears**, one per line as `word: count`.

Words are case-insensitive, and the punctuation marks `. , ! ?` attached to words must be ignored.

```text
Go, go, GO! Stop.
```
→
```text
go: 3
stop: 1
```

## Objective
Count occurrences with a dictionary.

## Starter
```python
text = input()
counts = {}
# Fill counts, then print each word and its count.
```

## Solution
```python
text = input()
counts = {}
for raw in text.split():
    word = raw.strip(".,!?").lower()
    if word:
        counts[word] = counts.get(word, 0) + 1
for word, count in counts.items():
    print(f"{word}: {count}")
```

## Explanation
`strip(".,!?")` removes those characters from both ends of each word. Dictionaries remember insertion order, so iterating `items()` prints words in order of first appearance.

## Hints
1. Clean each word: `raw.strip(".,!?").lower()`.
2. The counting pattern: `counts[word] = counts.get(word, 0) + 1`.
3. Loop over `counts.items()` to print `word: count`.

## Tests
```test name="Repeated words"
@@stdin
the cat saw the other cat
@@expect
the: 2
cat: 2
saw: 1
other: 1
```
```test name="Punctuation and case"
@@stdin
Go, go, GO! Stop.
@@expect
go: 3
stop: 1
```
