---
id: py-ex-list-stats
title: Statistiche rapide
---
## Description
Leggi una riga di interi separati da spazi. Stampa tre righe:

1. i numeri in ordine crescente, separati da spazi;
2. il numero più grande e il più piccolo, separati da uno spazio;
3. quanti numeri sono **strettamente maggiori** della media.

Per `5 3 9 1` la media è 4.5, quindi:

```text
1 3 5 9
9 1
2
```

## Objective
Convertire l'input in una lista e usare le operazioni e le funzioni predefinite sulle liste.

## Explanation
`split()` produce stringhe, quindi ognuna va convertita con `int`. `sorted` restituisce una nuova lista; `join` ha bisogno di stringhe, da qui `str(n)`. Contare con un accumulatore risponde all'ultima domanda.

## Hints
1. `input().split()` dà una lista di stringhe; converti ciascuna con `int()` (va bene un ciclo con `append`).
2. `sorted(numbers)`, `max(numbers)` e `min(numbers)` fanno quasi tutto. Per stampare una lista senza parentesi, unisci stringhe: `" ".join(...)`.
3. Calcola la media una volta con `sum(numbers) / len(numbers)`, poi conta i numeri maggiori.

## Test names
- Quattro numeri
- Un solo numero
- Duplicati
