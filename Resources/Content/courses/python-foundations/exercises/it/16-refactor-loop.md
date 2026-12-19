---
id: py-ex-refactor-loop
title: Riscrivi con una comprehension
---
## Description
`even_squares` funziona, ma è più lunga del necessario. Riscrivi il suo corpo come **un'unica list comprehension** che restituisce i quadrati dei numeri pari, senza `append`.

Il comportamento non deve cambiare: i test passano già con il codice attuale; i controlli sul codice verificano il refactoring.

## Objective
Sostituire lo schema «ciclo che costruisce una lista» con una comprehension.

## Explanation
Il ciclo ha esattamente la forma che esprime una comprehension: un'espressione (`n * n`), un'iterazione (`for n in numbers`) e un filtro (`if n % 2 == 0`).

## Hints
1. Individua le tre parti del ciclo: cosa viene aggiunto, su cosa si itera, cosa si filtra.
2. La forma generale è `[espressione for elemento in iterabile if condizione]`.
3. `return [n * n for n in numbers if n % 2 == 0]`.

## Test names
- Numeri misti
- Vuota
- Negativi
