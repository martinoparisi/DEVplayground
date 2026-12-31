---
id: py-ex-average
title: Sistema la media
---
## Description
`average(values)` dovrebbe restituire la media aritmetica di una lista di numeri **come float**, e `None` per una lista vuota. Ha due bug: il risultato è sbagliato per `[1, 2]` e va in crash con `[]`.

## Objective
Fare il debug di una funzione partendo dai risultati dei test.

## Explanation
`//` è la divisione intera e butta via la parte decimale; `/` restituisce sempre un float. Dividere per `len([])` solleva `ZeroDivisionError`, quindi la lista vuota va gestita prima della divisione.

## Hints
1. Esegui i test e leggi quali falliscono e come. Uno è un valore sbagliato, uno è un crash.
2. Quale operatore fa la divisione intera e quale quella vera?
3. Gestisci il caso vuoto all'inizio: `if not values: return None`.

## Test names
- Media con decimali
- Un solo valore
- Lista vuota
- Tre valori
