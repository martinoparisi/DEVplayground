---
id: fun-ex-max-of-three
title: Il più grande di tre
---
## Description
Leggi tre numeri interi, uno per riga, e stampa il più grande. **Non usare `max()`**: scrivi tu l'algoritmo con i confronti.

## Objective
Esprimere un algoritmo con precisione usando i confronti.

## Explanation
L'algoritmo del «più grande finora»: parti dal primo valore e sostituiscilo ogni volta che ne compare uno più grande. Funziona con qualsiasi quantità di valori e gestisce i pareggi in modo naturale.

## Hints
1. Tieni una variabile per «il più grande finora», che parte da `a`.
2. Confrontala con `b`, poi con `c`, sostituendola quando trovi qualcosa di più grande.
3. Bastano due `if` indipendenti: non serve `elif`.

## Test names
- Il più grande è l'ultimo
- Il più grande è il primo
- Negativi e pareggi
