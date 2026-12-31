## Piccolo di proposito

Go è stato progettato da Google per grandi team: ha poche funzionalità, un compilatore veloce, un formattatore integrato (`gofmt`) e una libreria standard che copre rete, JSON e test. Il codice ha lo stesso aspetto ovunque, il che lo rende facile da leggere.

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

- Ogni file inizia con `package`; gli eseguibili stanno nel `package main` con una `func main()`.
- Gli import sono espliciti, e un **import o una variabile non usati sono un errore di compilazione** — Go mantiene il codice in ordine.
- I nomi esportati iniziano con la maiuscola (`strings.ToUpper`); i nomi in minuscolo sono privati del pacchetto.

## Le funzioni restituiscono più valori

Le funzioni Go possono restituire più risultati. È così che vengono segnalati gli errori (lezione 4), ed è comodo per cose come «quoziente e resto»:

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

C'è una sola parola chiave per i cicli, `for`, che copre `while` (`for cond {}`), i cicli infiniti (`for {}`) e i cicli classici (`for i := 0; i < n; i++ {}`).

## Valori zero

Le variabili dichiarate senza valore ricevono il **valore zero** del loro tipo: `0`, `""`, `false`, oppure `nil` per puntatori, slice e map. Non esiste memoria «non inizializzata».

```quiz id=go-basics-q1 type=predict skill=go-basics lang=go
? Che cosa stampa?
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
> Ogni tipo ha un valore zero; `%q` stampa una stringa tra virgolette.
```

```quiz id=go-basics-q2 type=single skill=go-basics
? Che cosa succede se importi "os" ma non lo usi mai?
+ Il programma non compila
- A runtime viene stampato un avviso
- Niente; il compilatore toglie automaticamente gli import non usati
> Go tratta come errori gli import e le variabili locali non usati.
```

```exercise
go-ex-temperatures
```

> [!SUMMARY]
> - `package main` + `func main()` è il punto d'ingresso; `:=` dichiara con inferenza.
> - Le funzioni possono restituire più valori; `for` è l'unico ciclo.
> - Import/variabili non usati non compilano; le variabili non inizializzate contengono valori zero.
