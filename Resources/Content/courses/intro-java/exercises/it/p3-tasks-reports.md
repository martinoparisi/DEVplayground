---
id: java-proj-tasks-3
title: "Gestore di attività 3/3: ordinamento e statistiche"
---
## Description
Completa l'app con gli stream:

- ora `list` ordina per priorità (high → medium → low), poi per id; `list open` mostra solo le attività non fatte;
- `stats` stampa `<n> tasks, <d> done (<p>%) | open: high <h>, medium <m>, low <l>` dove `p` è arrotondato all'intero più vicino (0 quando non ci sono attività) e i conteggi delle attività aperte includono gli zeri.

## Objective
Ordinare, filtrare e aggregare collezioni con stream e collector.

## Explanation
Gli enum si confrontano nell'ordine di dichiarazione, quindi `Comparator.comparing(Task::priority)` ordina già high → medium → low. `groupingBy` con una `EnumMap` conta le attività aperte per priorità, e scorrere `Priority.values()` stampa ogni priorità, anche quelle senza attività.

## Hints
1. `Comparator.comparing(Task::priority).thenComparingInt(Task::id)`.
2. Filtra con `!onlyOpen || !t.done()` per `list open`.
3. `Collectors.groupingBy(Task::priority, () -> new EnumMap<>(Priority.class), Collectors.counting())`.

## Test names
- Elenco ordinato
- Statistiche
