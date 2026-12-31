---
id: go-ex-word-frequency
title: Top words
kind: write
difficulty: intermediate
runtime: go
lesson: go-collections
skills: go-collections
---
## Description
Write `func TopWords(text string, n int) []string` returning the `n` most frequent words of `text` (lower-cased, split on whitespace), most frequent first. Ties are broken alphabetically. If there are fewer than `n` distinct words, return them all.

## Objective
Count with a map, then sort a slice of keys with `sort.Slice`.

## Starter
```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

func TopWords(text string, n int) []string {
	words := strings.Fields(text)
	sort.Strings(words)
	return words
}
```

## Solution
```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

func TopWords(text string, n int) []string {
	counts := map[string]int{}
	for _, w := range strings.Fields(strings.ToLower(text)) {
		counts[w]++
	}
	words := make([]string, 0, len(counts))
	for w := range counts {
		words = append(words, w)
	}
	sort.Slice(words, func(i, j int) bool {
		if counts[words[i]] != counts[words[j]] {
			return counts[words[i]] > counts[words[j]]
		}
		return words[i] < words[j]
	})
	if len(words) > n {
		words = words[:n]
	}
	return words
}
```

## Explanation
The map counts occurrences; its keys go into a slice because maps can't be sorted. The `sort.Slice` comparison orders by count first and alphabetically for equal counts, so the result is deterministic.

## Hints
1. `strings.Fields(strings.ToLower(text))` splits and normalises.
2. Collect the map keys into a slice, then `sort.Slice` with a two-level comparison.
3. Truncate with `words[:n]` only if `len(words) > n`.

## Tests
```test name="Frequencies"
@@append
func main() {
	fmt.Println(TopWords("the cat and the hat and THE bat", 3))
}
@@expect
[the and bat]
```
```test name="Fewer words than n" hidden
@@append
func main() {
	fmt.Println(TopWords("b a", 5), len(TopWords("", 2)))
}
@@expect
[a b] 0
```
