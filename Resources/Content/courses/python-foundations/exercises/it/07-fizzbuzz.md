---
id: py-ex-fizzbuzz
title: FizzBuzz
---
## Description
Leggi un numero `n` e stampa i numeri da 1 a `n`, uno per riga, però:

- stampa `Fizz` al posto dei multipli di 3,
- `Buzz` al posto dei multipli di 5,
- `FizzBuzz` al posto dei multipli di entrambi.

## Objective
Combinare un ciclo di conteggio con condizioni ordinate.

## Explanation
`range(1, n + 1)` include `n`. Il caso «entrambi» deve venire per primo; altrimenti i multipli di 15 entrerebbero nel ramo dei multipli di 3 e stamperebbero `Fizz`.

## Hints
1. `range(1, n + 1)` produce 1 … n — ricorda che il valore di stop è escluso.
2. Un multiplo sia di 3 sia di 5 è un multiplo di 15.
3. Metti il controllo di FizzBuzz per primo nella catena `if`/`elif`.

## Test names
- Fino a 15
- Fino a 5
