## Slice: viste sugli array

Gli array in Go hanno una lunghezza fissa che fa parte del loro tipo (`[3]int`). Quasi sempre usi invece le **slice** (`[]int`): una slice è una vista con una lunghezza e una capacità su un array sottostante, e `append` la fa crescere.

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

> [!WARNING] Le slice condividono la memoria
> `nums[1:4]` non copia. Cambiare `middle[0]` cambia `nums[1]`. Usa `copy` o `slices.Clone` quando ti serve una slice indipendente.

## Map

Una map memorizza coppie chiave → valore. Leggere una chiave mancante restituisce il valore zero; la forma «comma ok» ti dice se la chiave esisteva.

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

`range` dà `indice, valore` per le slice e `chiave, valore` per le map; usa `_` per ignorarne uno.

```quiz id=go-coll-q1 type=predict skill=go-collections lang=go
? Che cosa stampa?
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
> `b` condivide l'array di `a` e ha capacità libera, quindi `append` scrive anche in `a[2]`.
```

```quiz id=go-coll-q2 type=truefalse skill=go-collections
? Scorrere una map con `range` visita sempre le chiavi in ordine di inserimento.
= false
> L'ordine delle map è casuale di proposito; ordina le chiavi quando l'ordine conta.
```

```exercise
go-ex-word-frequency
```

> [!SUMMARY]
> - Usa le slice (`[]T`) con `append`; le sotto-slice condividono la memoria.
> - Le map restituiscono valori zero per le chiavi mancanti; `v, ok := m[k]` verifica la presenza.
> - L'ordine di iterazione delle map è casuale — ordina le chiavi per un output deterministico.
