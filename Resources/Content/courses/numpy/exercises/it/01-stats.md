---
id: np-ex-stats
title: Statistiche di un array
---
## Description
Scrivi `describe(values)` che converta una lista di numeri in un array NumPy e restituisca un dizionario con `count`, `mean`, `std` (deviazione standard della popolazione), `min`, `max` e `range` — tutti come float Python arrotondati a 2 decimali tranne `count` (un int). Fallo senza cicli Python.

## Objective
Creare array e usare i metodi di aggregazione di NumPy.

## Explanation
`np.asarray(..., dtype=float)` costruisce l'array una volta sola; ogni statistica è poi un'unica chiamata vettorizzata. Convertire con `float()`/`int()` restituisce numeri Python semplici, che si stampano in modo pulito.

## Hints
1. `a = np.asarray(values, dtype=float)`.
2. Usa `a.mean()`, `a.std()`, `a.min()`, `a.max()`.
3. Racchiudi i risultati in `round(float(...), 2)`.

## Test names
- Descrizione
- Decimali
