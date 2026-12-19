---
id: c-ex-reverse
title: Inverti sul posto
---
## Description
Scrivi `void reverse(int *values, size_t count)` che inverta l'array **sul posto** usando due puntatori che si muovono l'uno verso l'altro. I test aggiungono un `main` che la chiama.

## Objective
Usare l'aritmetica dei puntatori e scambiare valori attraverso i puntatori.

## Explanation
`left` parte dal primo elemento e `right` dall'ultimo; a ogni passo vengono scambiati ed entrambi si spostano verso l'interno finché non si incontrano. Il ritorno anticipato gestisce gli array vuoti e di un solo elemento (ed evita di calcolare `values - 1`).

## Hints
1. `int *right = values + count - 1;` punta all'ultimo elemento.
2. Scambia `*left` e `*right` con una variabile temporanea.
3. Cicla finché `left < right`.

## Test names
- Lunghezza dispari
- Array pari e piccolissimi
