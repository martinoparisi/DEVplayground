---
id: js2-ex-pipe
title: pipe, memoize e aggiornamenti immutabili
---
## Description
Scrivi tre piccole utilità:

- `pipe(...fns)` restituisce una funzione che fa passare il suo argomento attraverso `fns` da sinistra a destra (`pipe()` restituisce l'argomento invariato);
- `memoize(fn)` restituisce una versione di una funzione a un argomento che calcola ogni risultato una sola volta;
- `setQuantity(cart, id, qty)` restituisce un **nuovo** carrello in cui l'articolo con quell'`id` ha la nuova `qty`; con `qty` 0 l'articolo viene rimosso. Il carrello originale e i suoi articoli non devono cambiare.

## Objective
Costruire funzioni di ordine superiore e aggiornare i dati in modo immutabile.

## Explanation
`reduce` fa passare il valore a turno attraverso ogni funzione, e senza funzioni restituisce semplicemente il valore iniziale. La cache vive nella closure creata da `memoize`, privata per ogni funzione memoizzata. `map` e `filter` producono sempre array nuovi, e `{ ...item, qty }` copia l'articolo modificato, quindi il carrello di chi chiama resta intatto.

## Hints
1. `pipe`: `input => fns.reduce((value, fn) => fn(value), input)`.
2. `memoize`: tieni una `Map` nella closure; controlla `cache.has(arg)` prima di chiamare `fn`.
3. `setQuantity`: `filter` per rimuovere, `map` con `{ ...item, qty }` per cambiare, poi `{ ...cart, items }`.

## Test names
- pipe
- memoize
- Carrello immutabile
