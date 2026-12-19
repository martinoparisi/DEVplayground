---
id: asm-ex-sum-array
title: Somma di un array
---
## Description
Scrivi `_sum` con la firma C `long sum(const long *values, long count)`: `x0` è l'indirizzo del primo elemento, `x1` il numero di elementi. Restituisci la somma (0 per un array vuoto).

## Objective
Ciclare sulla memoria con `ldr` e un indice o un post-incremento.

## Explanation
Lo `ldr x3, [x0], #8` post-indicizzato legge l'elemento corrente e fa avanzare il puntatore in una sola istruzione. `subs` decrementa il contatore e imposta i flag, quindi `b.ne` cicla finché non arriva a zero. `cbz` gestisce l'array vuoto.

## Hints
1. Tieni il totale corrente in un registro temporaneo (x2), partendo da 0.
2. `ldr x3, [x0], #8` carica e passa all'elemento successivo.
3. Decrementa il conteggio con `subs` e cicla finché non è zero; restituisci il totale in x0.

## Test names
- Cinque numeri
- Array vuoto
