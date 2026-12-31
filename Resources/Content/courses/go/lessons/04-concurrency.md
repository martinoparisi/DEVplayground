## Errors are values

Go has no exceptions for ordinary failures. Functions return an `error` as their last result, and callers check it immediately:

```go
package main

import (
	"errors"
	"fmt"
	"strconv"
)

var ErrNegative = errors.New("negative quantity")

func parseQuantity(s string) (int, error) {
	n, err := strconv.Atoi(s)
	if err != nil {
		return 0, fmt.Errorf("parse %q: %w", s, err)   // %w wraps the cause
	}
	if n < 0 {
		return 0, ErrNegative
	}
	return n, nil
}

func main() {
	for _, input := range []string{"12", "-3", "abc"} {
		n, err := parseQuantity(input)
		switch {
		case errors.Is(err, ErrNegative):
			fmt.Println(input, "→ rejected:", err)
		case err != nil:
			fmt.Println(input, "→ error:", err)
		default:
			fmt.Println(input, "→", n)
		}
	}
}
```

`errors.Is` looks through wrapped errors, so callers can react to specific causes.

## Goroutines and channels

A **goroutine** is a function running concurrently, started with `go f()`. Goroutines are cheap (thousands are fine). They communicate through **channels**: typed pipes where a send waits for a receiver (or for buffer space).

```go
package main

import (
	"fmt"
	"sync"
)

func square(id int, jobs <-chan int, results chan<- string, wg *sync.WaitGroup) {
	defer wg.Done()
	for n := range jobs {
		results <- fmt.Sprintf("worker %d: %d² = %d", id, n, n*n)
	}
}

func main() {
	jobs := make(chan int, 10)
	results := make(chan string, 10)
	var wg sync.WaitGroup
	for id := 1; id <= 3; id++ {
		wg.Add(1)
		go square(id, jobs, results, &wg)
	}
	for n := 1; n <= 5; n++ {
		jobs <- n
	}
	close(jobs)          // workers' range loops end when the channel is closed and drained
	wg.Wait()
	close(results)
	count := 0
	for range results {
		count++
	}
	fmt.Println(count, "results")
}
```

- `defer` schedules a call for when the function returns — perfect for `wg.Done()`, closing files or unlocking mutexes.
- The order in which workers finish is **not deterministic**; that's why this program only prints the count.
- Sharing memory between goroutines requires a `sync.Mutex`; the Go proverb is "share memory by communicating".

```quiz id=go-conc-q1 type=multiple skill=go-concurrency
? Which statements are true?
+ Receiving from a closed, empty channel returns the zero value immediately
+ `wg.Wait()` blocks until the counter added with `wg.Add` reaches zero
- Goroutines always run in the order they were started
- Sending on a closed channel just does nothing
> Sending on a closed channel panics; scheduling order is not guaranteed.
```

```quiz id=go-conc-q2 type=predict skill=go-concurrency lang=go
? What does this print?
~~~
package main

import "fmt"

func main() {
	ch := make(chan int, 3)
	ch <- 1
	ch <- 2
	close(ch)
	sum := 0
	for v := range ch {
		sum += v
	}
	v, ok := <-ch
	fmt.Println(sum, v, ok)
}
~~~
= 3 0 false
> `range` drains the buffered values; afterwards a receive returns the zero value and `ok == false`.
```

```exercise
go-ex-parallel-sum
```

> [!SUMMARY]
> - Return `error` last and check `if err != nil` right away; wrap with `%w`, test with `errors.Is`.
> - `go f()` starts a goroutine; channels pass values safely; `WaitGroup` waits for a group.
> - Close channels from the sending side; never rely on goroutine scheduling order.
