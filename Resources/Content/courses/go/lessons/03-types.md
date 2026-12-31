## Structs and methods

Go has no classes. You define a `struct` type and attach **methods** to it with a receiver. A pointer receiver (`*Account`) lets the method modify the value; a value receiver works on a copy.

```go
package main

import "fmt"

type Account struct {
	Owner   string
	Balance int
}

func (a Account) Describe() string {            // value receiver: read-only copy
	return fmt.Sprintf("%s has %d€", a.Owner, a.Balance)
}

func (a *Account) Deposit(amount int) {          // pointer receiver: modifies the original
	a.Balance += amount
}

func main() {
	acc := Account{Owner: "Ada", Balance: 100}
	acc.Deposit(50)                              // Go takes &acc automatically
	fmt.Println(acc.Describe())
}
```

## Interfaces are satisfied implicitly

An **interface** is a set of method signatures. Any type with those methods satisfies it — no `implements` keyword. This keeps packages decoupled: you can write an interface for a type you don't own.

```go
package main

import (
	"fmt"
	"math"
)

type Shape interface {
	Area() float64
	Name() string
}

type Circle struct{ R float64 }
type Rect struct{ W, H float64 }

func (c Circle) Area() float64 { return math.Pi * c.R * c.R }
func (c Circle) Name() string  { return "circle" }
func (r Rect) Area() float64   { return r.W * r.H }
func (r Rect) Name() string    { return "rect" }

func total(shapes []Shape) float64 {
	sum := 0.0
	for _, s := range shapes {
		sum += s.Area()
	}
	return sum
}

func main() {
	shapes := []Shape{Circle{1}, Rect{2, 3}}
	for _, s := range shapes {
		fmt.Printf("%s %.2f\n", s.Name(), s.Area())
	}
	fmt.Printf("total %.2f\n", total(shapes))
}
```

The most famous interface is `fmt.Stringer` (`String() string`): implement it and `fmt.Println` uses it to print your type.

```quiz id=go-types-q1 type=predict skill=go-types lang=go
? What does this print?
~~~
package main

import "fmt"

type Counter struct{ n int }

func (c Counter) IncValue()    { c.n++ }
func (c *Counter) IncPointer() { c.n++ }

func main() {
	c := Counter{}
	c.IncValue()
	c.IncPointer()
	c.IncPointer()
	fmt.Println(c.n)
}
~~~
= 2
> The value receiver increments a copy; only the two pointer-receiver calls change `c`.
```

```quiz id=go-types-q2 type=single skill=go-types
? A type `Dog` has a method `Speak() string`. What is needed for it to satisfy `type Speaker interface { Speak() string }`?
+ Nothing else: having the method is enough
- Declaring `type Dog implements Speaker`
- Embedding `Speaker` in the `Dog` struct
> Interface satisfaction in Go is structural and implicit.
```

```exercise
go-ex-stringer
```

> [!SUMMARY]
> - Methods attach to types through receivers; use pointer receivers to modify.
> - Interfaces are satisfied implicitly by having the methods.
> - Small interfaces (one or two methods) are idiomatic: `Stringer`, `io.Reader`, `error`.
