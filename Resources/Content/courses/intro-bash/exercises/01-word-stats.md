---
id: bash-ex-word-stats
title: Most frequent word
kind: write
difficulty: beginner
runtime: bash
lesson: bash-intro
skills: bash-basics
---
## Description
Your script receives text on standard input. Print:

1. the number of lines,
2. the most frequent word (lowercased) and its count, as `word count`.

Words are separated by spaces. If two words tie, print the alphabetically first one.

## Objective
Combine standard tools with pipes.

## Starter
```bash
# Read all input once, then analyse it.
```

## Solution
```bash
text=$(cat)
printf '%s\n' "$text" | wc -l | tr -d ' '
printf '%s\n' "$text" | tr 'A-Z' 'a-z' | tr -s ' ' '\n' | grep -v '^$' | sort | uniq -c | sort -k1,1nr -k2,2 | head -n 1 | awk '{print $2, $1}'
```

## Explanation
`cat` captures stdin so it can be analysed twice. `tr` lowercases and puts one word per line; `sort | uniq -c` counts; sorting by count descending and then word ascending makes ties deterministic; `awk` swaps the columns.

## Hints
1. Save stdin in a variable: `text=$(cat)`, then pipe it with `printf '%s\n' "$text" | …`.
2. One word per line: `tr -s ' ' '\n'`; lowercase: `tr 'A-Z' 'a-z'`.
3. Count with `sort | uniq -c`, rank with `sort -k1,1nr -k2,2`, keep the first with `head -n 1`.

## Tests
```test name="Two lines"
@@stdin
the cat and the dog
The end
@@expect
2
the 3
```
```test name="Tie broken alphabetically"
@@stdin
b a b a c
@@expect
1
a 2
```
