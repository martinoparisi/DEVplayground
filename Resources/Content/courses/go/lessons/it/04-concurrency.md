## Gli errori sono valori

Go non ha eccezioni per i fallimenti ordinari. Le funzioni restituiscono un `error` come ultimo risultato, e chi chiama lo controlla subito:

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

`errors.Is` guarda dentro gli errori avvolti, così chi chiama può reagire a cause specifiche.

## Goroutine e canali

Una **goroutine** è una funzione eseguita in modo concorrente, avviata con `go f()`. Le goroutine costano poco (migliaia vanno benissimo). Comunicano tramite i **canali**: tubi tipizzati in cui un invio aspetta un ricevitore (o spazio nel buffer).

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

- `defer` programma una chiamata per quando la funzione termina — perfetto per `wg.Done()`, chiudere file o sbloccare mutex.
- L'ordine in cui i worker finiscono **non è deterministico**; per questo il programma stampa solo il conteggio.
- Condividere memoria tra goroutine richiede un `sync.Mutex`; il proverbio di Go è «condividi la memoria comunicando».

```quiz id=go-conc-q1 type=multiple skill=go-concurrency
? Quali affermazioni sono vere?
+ Ricevere da un canale chiuso e vuoto restituisce subito il valore zero
+ `wg.Wait()` si blocca finché il contatore aggiunto con `wg.Add` non arriva a zero
- Le goroutine vengono sempre eseguite nell'ordine in cui sono state avviate
- Inviare su un canale chiuso semplicemente non fa nulla
> Inviare su un canale chiuso provoca un panic; l'ordine di esecuzione non è garantito.
```

```quiz id=go-conc-q2 type=predict skill=go-concurrency lang=go
? Che cosa stampa?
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
> `range` svuota i valori nel buffer; dopo, una ricezione restituisce il valore zero e `ok == false`.
```

```exercise
go-ex-parallel-sum
```

> [!SUMMARY]
> - Restituisci `error` per ultimo e controlla subito `if err != nil`; avvolgi con `%w`, verifica con `errors.Is`.
> - `go f()` avvia una goroutine; i canali passano valori in sicurezza; `WaitGroup` aspetta un gruppo.
> - Chiudi i canali dal lato di chi invia; non contare mai sull'ordine di esecuzione delle goroutine.
