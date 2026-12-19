---
id: go-ex-parallel-sum
title: Parallel sum with goroutines
kind: write
difficulty: advanced
runtime: go
lesson: go-concurrency
skills: go-concurrency
---
## Description
Write `func ParallelSum(nums []int, parts int) int` that splits `nums` into `parts` chunks (the last chunk may be shorter), sums each chunk **in its own goroutine**, sends the partial sums over a channel, and returns the total. `parts` is at least 1; with more parts than numbers, some chunks are simply empty.

## Objective
Start goroutines, collect results through a channel, and avoid data races.

## Starter
```go
package main

import "fmt"

func ParallelSum(nums []int, parts int) int {
	total := 0
	for _, n := range nums {
		go func() { total += n }()
	}
	return total
}
```

## Solution
```go
package main

import "fmt"

func ParallelSum(nums []int, parts int) int {
	results := make(chan int, parts)
	size := (len(nums) + parts - 1) / parts
	for p := 0; p < parts; p++ {
		start := p * size
		end := start + size
		if start > len(nums) {
			start = len(nums)
		}
		if end > len(nums) {
			end = len(nums)
		}
		go func(chunk []int) {
			sum := 0
			for _, n := range chunk {
				sum += n
			}
			results <- sum
		}(nums[start:end])
	}
	total := 0
	for p := 0; p < parts; p++ {
		total += <-results
	}
	return total
}
```

## Explanation
Each goroutine owns its chunk and only *sends* its result, so no variable is written by two goroutines. The main goroutine receives exactly `parts` values, which also waits for every worker. The starter has a data race (many goroutines writing `total`) and returns before they finish.

## Hints
1. Make a buffered channel `make(chan int, parts)`.
2. Compute the chunk size with `(len(nums) + parts - 1) / parts` and clamp `start`/`end` to `len(nums)`.
3. Receive exactly `parts` times from the channel and add the values.

## Tests
```test name="Even split"
@@append
func main() {
	nums := make([]int, 1000)
	for i := range nums {
		nums[i] = i + 1
	}
	fmt.Println(ParallelSum(nums, 4), ParallelSum(nums, 7))
}
@@expect
500500 500500
```
```test name="More parts than numbers" hidden
@@append
func main() {
	fmt.Println(ParallelSum([]int{5, 6}, 5), ParallelSum([]int{}, 2))
}
@@expect
11 0
```
