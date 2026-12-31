## Slices: views over arrays

Arrays in Go have a fixed length that is part of their type (`[3]int`). You almost always use **slices** (`[]int`) instead: a slice is a view with a length and a capacity over an underlying array, and `append` grows it.

```go
package main

import "fmt"

func main() {
	nums := []int{3, 1, 4}
	nums = append(nums, 1, 5)        // append returns the (possibly new) slice
	fmt.Println(nums, len(nums))

	middle := nums[1:4]              // elements 1, 2, 3 (end excluded)
	middle[0] = 99                   // shares memory with nums!
	fmt.Println(nums, middle)

	squares := make([]int, 0, 5)     // length 0, capacity 5
	for i := 1; i <= 5; i++ {
		squares = append(squares, i*i)
	}
	fmt.Println(squares)
}
```

> [!WARNING] Slices share memory
> `nums[1:4]` does not copy. Changing `middle[0]` changes `nums[1]`. Use `copy` or `slices.Clone` when you need an independent slice.

## Maps

A map stores key → value pairs. Reading a missing key returns the zero value; the "comma ok" form tells you whether the key existed.

```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

func main() {
	text := "go is fun and go is fast"
	counts := map[string]int{}
	for _, word := range strings.Fields(text) {
		counts[word]++
	}
	if n, ok := counts["go"]; ok {
		fmt.Println("go appears", n, "times")
	}
	_, found := counts["rust"]
	fmt.Println("rust found:", found)

	keys := make([]string, 0, len(counts))
	for k := range counts {
		keys = append(keys, k)
	}
	sort.Strings(keys)               // map iteration order is random: sort for stable output
	fmt.Println(keys)
}
```

`range` gives `index, value` for slices and `key, value` for maps; use `_` to ignore one.

```quiz id=go-coll-q1 type=predict skill=go-collections lang=go
? What does this print?
~~~
package main

import "fmt"

func main() {
	a := []int{1, 2, 3}
	b := a[:2]
	b[1] = 20
	b = append(b, 30)
	fmt.Println(a, b)
}
~~~
= [1 20 30] [1 20 30]
> `b` shares `a`'s array and has spare capacity, so `append` writes into `a[2]` too.
```

```quiz id=go-coll-q2 type=truefalse skill=go-collections
? Iterating over a map with `range` always visits keys in insertion order.
= false
> Map order is deliberately randomised; sort the keys when order matters.
```

```exercise
go-ex-word-frequency
```

> [!SUMMARY]
> - Use slices (`[]T`) with `append`; sub-slices share memory.
> - Maps return zero values for missing keys; `v, ok := m[k]` checks presence.
> - Map iteration order is random — sort keys for deterministic output.
