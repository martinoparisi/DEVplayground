## Small on purpose

Go was designed at Google for large teams: it has few features, a fast compiler, a built-in formatter (`gofmt`) and a standard library that covers networking, JSON and testing. Code looks the same everywhere, which makes it easy to read.

```go
package main

import (
	"fmt"
	"strings"
)

func main() {
	name := "Gopher"           // := declares and infers the type
	var year int = 2009        // explicit form
	fmt.Println("Hello,", name, "born in", year)
	fmt.Printf("%s has %d letters\n", strings.ToUpper(name), len(name))
}
```

- Every file starts with `package`; executables live in `package main` with a `func main()`.
- Imports are explicit, and an **unused import or variable is a compile error** — Go keeps code tidy.
- Exported names start with a capital letter (`strings.ToUpper`); lowercase names are private to the package.

## Functions return several values

Go functions can return multiple results. This is how errors are reported (lesson 4), and it is handy for things like "quotient and remainder":

```go
package main

import "fmt"

func divmod(a, b int) (int, int) {
	return a / b, a % b
}

func stats(values ...float64) (min, max float64) {   // variadic + named results
	min, max = values[0], values[0]
	for _, v := range values {
		if v < min {
			min = v
		}
		if v > max {
			max = v
		}
	}
	return
}

func main() {
	q, r := divmod(17, 5)
	lo, hi := stats(3.5, -1, 8)
	fmt.Println(q, r, lo, hi)
}
```

There is only one loop keyword, `for`, which covers `while` (`for cond {}`), infinite loops (`for {}`) and classic loops (`for i := 0; i < n; i++ {}`).

## Zero values

Variables declared without a value get their type's **zero value**: `0`, `""`, `false`, or `nil` for pointers, slices and maps. There is no "uninitialised" memory.

```quiz id=go-basics-q1 type=predict skill=go-basics lang=go
? What does this print?
~~~
package main

import "fmt"

func main() {
	var count int
	var label string
	var ready bool
	fmt.Printf("%d|%q|%t\n", count, label, ready)
}
~~~
= 0|""|false
> Each type has a zero value; `%q` prints a quoted string.
```

```quiz id=go-basics-q2 type=single skill=go-basics
? What happens if you import "os" but never use it?
+ The program does not compile
- A warning is printed at runtime
- Nothing; unused imports are removed automatically by the compiler
> Go treats unused imports and local variables as errors.
```

```exercise
go-ex-temperatures
```

> [!SUMMARY]
> - `package main` + `func main()` is the entry point; `:=` declares with inference.
> - Functions may return several values; `for` is the only loop.
> - Unused imports/variables don't compile; uninitialised variables hold zero values.
