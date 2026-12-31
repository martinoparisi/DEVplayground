---
id: py-proj-calc-1
title: "Calcolatrice 1/3: calcola un'espressione"
---
## Description
Leggi una riga che contiene un'espressione della forma `sinistro operatore destro`, separati da spazi — per esempio `3 + 4` o `10 / 4`. Supporta `+`, `-`, `*` e `/`, e stampa il risultato:

- se il risultato è un numero intero, stampalo **senza** decimali (`7`, non `7.0`);
- altrimenti stampalo arrotondato a 2 decimali (`0.33`).

Struttura il codice con due funzioni — `calculate(left, operator, right)` e `format_number(value)` — così le prossime tappe potranno costruirci sopra.

## Objective
Interpretare l'input e separare il calcolo dalla formattazione.

## Explanation
Convertire entrambi gli operandi con `float` fa funzionare i decimali. `value == int(value)` riconosce i numeri interi, che vengono stampati passando da `int` per togliere il `.0`.

## Hints
1. `line.split()` trasforma `"3 + 4"` in `["3", "+", "4"]`; spacchettalo in tre nomi.
2. In `calculate`, confronta `operator` con ogni simbolo e restituisci il calcolo corrispondente.
3. Un float è intero quando `value == int(value)`; in quel caso stampa `str(int(value))`, altrimenti `str(round(value, 2))`.

## Test names
- Addizione
- Divisione con decimali
- Operando decimale
- Risultato negativo
- Arrotondamento
