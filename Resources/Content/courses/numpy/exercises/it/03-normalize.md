---
id: np-ex-normalize
title: Scaling min–max con il broadcasting
---
## Description
Scrivi `minmax(data)` che scali **ogni colonna** di un array 2-D nell'intervallo 0–1: `(x - minimo_colonna) / (massimo_colonna - minimo_colonna)`. Una colonna costante (max == min) diventa tutta a zero invece di dividere per zero. Restituisci il risultato arrotondato a 3 decimali. Niente cicli Python.

## Objective
Aggregare lungo un asse e rifare il broadcasting del risultato.

## Explanation
`min(axis=0)` e `max(axis=0)` hanno forma `(colonne,)`, che fa broadcasting con `(righe, colonne)`. Sostituire con 1 gli intervalli nulli evita la divisione per zero; poiché in una colonna costante `data - low` vale 0, lì il risultato è 0.

## Hints
1. Minimi per colonna: `data.min(axis=0)`.
2. `(data - low) / span` fa broadcasting sulle righe.
3. Usa `np.where(span == 0, 1, span)` per proteggere le colonne costanti.

## Test names
- Colonne scalate in modo indipendente
