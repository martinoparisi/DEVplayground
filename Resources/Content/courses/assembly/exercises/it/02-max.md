---
id: asm-ex-max
title: Il massimo di tre
---
## Description
Scrivi `_max3` che restituisca il più grande di tre numeri **con segno** passati in `x0`, `x1` e `x2`.

## Objective
Confrontare con `cmp` e scegliere con i salti o con `csel`.

## Explanation
Due passi di confronto e selezione tengono il massimo corrente in x0 senza alcun salto. `gt` è la condizione «maggiore di» con segno, quindi i numeri negativi si confrontano correttamente.

## Hints
1. Tieni in x0 il valore migliore finora.
2. `cmp x1, x0` poi `csel x0, x1, x0, gt`.
3. Ripeti per x2. Usa le condizioni con segno (`gt`, non `hi`).

## Test names
- Massimo nel mezzo
- Tutti negativi
