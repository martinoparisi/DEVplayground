---
id: py-ex-leap-year
title: Anno bisestile
---
## Description
Leggi un anno e stampa `leap` se è bisestile, altrimenti `common`.

La regola gregoriana: un anno è bisestile se è divisibile per 4 — **tranne** gli anni divisibili per 100, che sono bisestili solo se sono divisibili anche per 400.

| Anno | Risultato |
|------|--------|
| 2024 | leap |
| 1900 | common |
| 2000 | leap |

## Objective
Tradurre una regola con eccezioni in condizioni ordinate correttamente.

## Explanation
Controllare per prima la regola più specifica (divisibile per 400) rende semplice ogni ramo successivo. Una versione equivalente su una riga è `year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)`.

## Hints
1. «Divisibile per n» significa `year % n == 0`.
2. Controlla prima il caso più specifico: 400, poi 100, poi 4.
3. In una catena `if`/`elif` viene eseguito solo il primo ramo vero — quindi il 1900 deve finire nel ramo «divisibile per 100» prima di quello «divisibile per 4».

## Test names
- 2024
- 1900
- 2000
- 2023
- 2100
