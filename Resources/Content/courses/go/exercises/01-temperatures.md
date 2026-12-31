---
id: go-ex-temperatures
title: Temperature statistics
kind: write
difficulty: beginner
runtime: go
lesson: go-basics
skills: go-basics
---
## Description
The first input line is `n`, followed by `n` temperatures (decimal numbers, separated by spaces or new lines). Print the minimum, maximum and average with one decimal:

```text
min -2.5 max 12.0 avg 4.8
```

## Objective
Read input with `fmt.Scan`, loop, and format with `fmt.Printf`.

## Starter
```go
package main

import "fmt"

func main() {
	var n int
	fmt.Scan(&n)
	fmt.Println("min 0 max 0 avg 0")
}
```

## Solution
```go
package main

import "fmt"

func main() {
	var n int
	fmt.Scan(&n)
	var min, max, sum float64
	for i := 0; i < n; i++ {
		var t float64
		fmt.Scan(&t)
		if i == 0 || t < min {
			min = t
		}
		if i == 0 || t > max {
			max = t
		}
		sum += t
	}
	fmt.Printf("min %.1f max %.1f avg %.1f\n", min, max, sum/float64(n))
}
```

## Explanation
`fmt.Scan(&t)` reads the next whitespace-separated value into `t`. Initialising `min`/`max` from the first value avoids special sentinel numbers. `float64(n)` converts the count, because Go never converts numeric types implicitly.

## Hints
1. Loop `n` times and `fmt.Scan(&t)` into a `float64`.
2. Use `i == 0` to initialise `min` and `max`.
3. `sum / float64(n)` — Go needs the explicit conversion.

## Tests
```test name="Mixed values"
@@stdin
4
3.5 -2.5
12 6.2
@@expect
min -2.5 max 12.0 avg 4.8
```
```test name="Single value" hidden
@@stdin
1
7
@@expect
min 7.0 max 7.0 avg 7.0
```
