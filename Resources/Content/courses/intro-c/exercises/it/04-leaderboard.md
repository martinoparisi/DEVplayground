---
id: c-ex-leaderboard
title: Classifica
---
## Description
Leggi `n`, poi `n` righe `nome punti` (i nomi hanno al massimo 31 caratteri e nessuno spazio). Stampa i giocatori ordinati per punti (dal più alto), parità in ordine alfabetico per nome, numerati da 1:

```text
1. Ada 95
2. Alan 81
3. Linus 81
```

## Objective
Memorizzare record in un array di struct e ordinarli con `qsort`.

## Explanation
`qsort` chiama `compare` con i puntatori a due `Player`. Restituire `y->points - x->points` ordina in modo decrescente; `strcmp` risolve le parità in ordine alfabetico. `%31s` impedisce di scrivere in `name` più di 31 caratteri più il terminatore.

## Hints
1. Scrivi `static int compare(const void *a, const void *b)` e converti in `const Player *`.
2. Punti decrescenti: `y->points - x->points`; parità: `strcmp(x->name, y->name)`.
3. Chiama `qsort(players, n, sizeof players[0], compare)`.

## Test names
- Parità
- Già ordinato
