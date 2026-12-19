## Struct e metodi

Go non ha classi. Definisci un tipo `struct` e gli colleghi dei **metodi** con un ricevitore. Un ricevitore puntatore (`*Account`) permette al metodo di modificare il valore; un ricevitore valore lavora su una copia.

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

## Le interface vengono soddisfatte implicitamente

Un'**interface** è un insieme di firme di metodi. Qualsiasi tipo che abbia quei metodi la soddisfa — niente parola chiave `implements`. Questo mantiene i pacchetti disaccoppiati: puoi scrivere un'interface per un tipo che non è tuo.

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

L'interface più famosa è `fmt.Stringer` (`String() string`): implementala e `fmt.Println` la userà per stampare il tuo tipo.

```quiz id=go-types-q1 type=predict skill=go-types lang=go
? Che cosa stampa?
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
> Il ricevitore valore incrementa una copia; solo le due chiamate con ricevitore puntatore cambiano `c`.
```

```quiz id=go-types-q2 type=single skill=go-types
? Un tipo `Dog` ha un metodo `Speak() string`. Che cosa serve perché soddisfi `type Speaker interface { Speak() string }`?
+ Nient'altro: basta avere il metodo
- Dichiarare `type Dog implements Speaker`
- Incorporare `Speaker` nella struct `Dog`
> In Go la soddisfazione delle interface è strutturale e implicita.
```

```exercise
go-ex-stringer
```

> [!SUMMARY]
> - I metodi si collegano ai tipi tramite i ricevitori; usa ricevitori puntatore per modificare.
> - Le interface vengono soddisfatte implicitamente avendo i metodi.
> - Le interface piccole (uno o due metodi) sono idiomatiche: `Stringer`, `io.Reader`, `error`.
