---
id: kt-ex-grades
title: Voti in lettere
---
## Description
Scrivi `fun letter(score: Int): String` usando `when`:

| Punteggio | Lettera |
|-------|--------|
| 90–100 | A |
| 80–89 | B |
| 70–79 | C |
| 60–69 | D |
| 0–59 | F |
| qualsiasi altro | `invalid` |

## Objective
Usare `when` con gli intervalli come espressione.

## Explanation
`when (score)` con i rami `in a..b` si legge come la tabella dei voti stessa, e il ramo `else` cattura i valori fuori intervallo.

## Hints
1. `when (score) { in 90..100 -> "A" ... }`.
2. Gli intervalli includono entrambi gli estremi.
3. Aggiungi un `else` per i punteggi fuori da 0–100.

## Test names
- Voti
- Punteggi non validi
