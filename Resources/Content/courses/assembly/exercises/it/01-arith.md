---
id: asm-ex-arith
title: Una piccola formula
---
## Description
Scrivi una funzione `_formula` che riceva `a` in `x0` e `b` in `x1` e restituisca `(a + b) * 3 - a` in `x0`. Non scrivere `_main`: ogni test aggiunge il proprio `_main` che chiama `_formula` e stampa il risultato.

## Objective
Usare add, mul e sub sui registri e tornare con `ret`.

## Explanation
I registri temporanei (x2, x3) contengono i valori intermedi così l'`a` originale in x0 è ancora disponibile per la sottrazione finale. Il risultato deve finire in x0.

## Hints
1. Calcola `a + b` in un registro temporaneo come x2.
2. `mul` richiede entrambi gli operandi nei registri: prima metti 3 in x3.
3. Sottrai x0 dal prodotto e memorizza il risultato in x0.

## Test names
- Numeri positivi
- Numeri negativi
