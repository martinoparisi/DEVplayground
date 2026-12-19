---
id: go-ex-stringer
title: A printable money type
kind: write
difficulty: intermediate
runtime: go
lesson: go-types
skills: go-types
---
## Description
Create a type `Money` that stores an amount in **cents** (`int64`) and implements `fmt.Stringer`, so that `fmt.Println(Money(123456))` prints `€1,234.56`. Negative amounts print as `-€12.05`. Thousands are separated by commas.

Also add a method `Add(other Money) Money`.

## Objective
Define a named type, add methods, and satisfy an interface implicitly.

## Starter
```go
package main

import "fmt"

type Money int64
```

## Solution
```go
package main

import (
	"fmt"
	"strconv"
)

type Money int64

func (m Money) Add(other Money) Money { return m + other }

func (m Money) String() string {
	sign := ""
	if m < 0 {
		sign = "-"
		m = -m
	}
	euros := strconv.FormatInt(int64(m)/100, 10)
	for i := len(euros) - 3; i > 0; i -= 3 {
		euros = euros[:i] + "," + euros[i:]
	}
	return fmt.Sprintf("%s€%s.%02d", sign, euros, int64(m)%100)
}
```

## Explanation
Because `Money` has a `String() string` method it satisfies `fmt.Stringer`, and every `fmt` print function uses it automatically. Working in integer cents avoids floating-point rounding errors.

## Hints
1. `func (m Money) String() string { ... }` is all `fmt` needs.
2. Split into euros (`m / 100`) and cents (`m % 100`, printed with `%02d`).
3. Insert commas into the euro digits from the right, every three characters.

## Tests
```test name="Formatting"
@@append
func main() {
	fmt.Println(Money(123456), Money(5), Money(-1205))
}
@@expect
€1,234.56 €0.05 -€12.05
```
```test name="Add" hidden
@@append
func main() {
	fmt.Println(Money(99999950).Add(Money(50)))
}
@@expect
€1,000,000.00
```
