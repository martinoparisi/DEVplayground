---
id: sui-ex-identifiable
title: Liste con identità stabile
---
## Description
Implementa le operazioni che esegue una `List` di SwiftUI, usando l'identità invece delle posizioni:

- `remove(atOffsets:)` toglie gli elementi agli indici dati (come `.onDelete`, che passa un `IndexSet` — qui un `Set<Int>`);
- `move(fromOffsets:toOffset:)` sposta gli elementi agli indici dati in modo che finiscano prima dell'elemento che si trova ora a `toOffset` (come `.onMove`; `toOffset` può essere uguale a `count`);
- `toggle(id:)` inverte `done` dell'attività con quell'id (e non fa nulla se non esiste più).

## Objective
Manipolare collezioni identificate come fa la modifica di una List.

## Explanation
Togliere a partire dall'indice più alto mantiene validi gli indici rimanenti. Per gli spostamenti, la destinazione si riferisce all'array *prima* della rimozione, quindi si sposta a sinistra di tanti posti quanti sono gli elementi spostati che stavano sopra. `toggle` cerca l'attività per id, quindi funziona anche dopo che la lista è stata riordinata.

## Hints
1. Togli gli indici in ordine decrescente.
2. Per `move`, raccogli prima gli elementi da spostare, calcola la destinazione corretta, rimuovi, poi inserisci.
3. `firstIndex(where: { $0.id == id })` trova un elemento per identità.

## Test names
- Cancellare, spostare, alternare
