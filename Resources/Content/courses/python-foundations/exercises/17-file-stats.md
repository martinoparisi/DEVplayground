---
id: py-ex-file-stats
title: Write, then read a file
kind: write
difficulty: intermediate
runtime: python
lesson: py-modules-files
skills: py-files
---
## Description
The first input line is a number `N`; the next `N` lines are text. Your program must:

1. write those `N` lines to a file called `notes.txt`;
2. **reopen** `notes.txt` and, reading from the file, print:

```text
lines: <number of lines>
words: <number of words>
longest: <the longest line>
```

If several lines are equally long, print the first of them.

## Objective
Write and read files safely with `with open(...)`.

## Starter
```python
n = int(input())
# 1. Write the next n lines to notes.txt
# 2. Read notes.txt back and print the statistics
```

## Solution
```python
n = int(input())
with open("notes.txt", "w", encoding="utf-8") as f:
    for _ in range(n):
        f.write(input() + "\n")

lines = 0
words = 0
longest = ""
with open("notes.txt", encoding="utf-8") as f:
    for line in f:
        line = line.rstrip("\n")
        lines += 1
        words += len(line.split())
        if len(line) > len(longest):
            longest = line
print("lines:", lines)
print("words:", words)
print("longest:", longest)
```

## Explanation
`write` does not add newlines, so each line gets `"\n"`. When reading back, each line ends with `"\n"`, removed by `rstrip`. Using `>` (not `>=`) keeps the first of equally long lines.

## Hints
1. Open with mode `"w"` to write, and add `"\n"` yourself after each line.
2. Open again in read mode and loop over the file object line by line.
3. Strip the newline from each line before measuring it; `len(line.split())` counts words.

## Tests
```test name="Three lines"
@@stdin
3
first line
the second line is long
third
@@expect
lines: 3
words: 8
longest: the second line is long
```
```test name="One line" hidden
@@stdin
1
hello
@@expect
lines: 1
words: 1
longest: hello
```

## Checks
- require `open\(` Use files: write the lines to notes.txt and read them back.
