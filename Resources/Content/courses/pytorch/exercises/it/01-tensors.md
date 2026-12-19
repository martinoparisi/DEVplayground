---
id: pt-ex-tensors
title: Statistiche di un batch con i tensori
---
## Description
Scrivi `summarize(batch)` per un tensore 2-D di forma `(esempi, feature)`. Restituisci una tupla di liste Python (arrotondate a 2 decimali):

1. la media di ogni feature (colonna);
2. l'indice dell'esempio (riga) con la somma più grande;
3. il batch normalizzato in modo che ogni feature abbia media 0 (sottrai le medie delle colonne), appiattito riga per riga.

## Objective
Ridurre lungo le dimensioni e fare broadcasting con i tensori.

## Explanation
`mean(dim=0)` comprime gli esempi, lasciando un valore per feature; sottrarlo fa broadcasting sulle righe. `sum(dim=1).argmax()` trova la riga con il totale più grande.

## Hints
1. `batch.mean(dim=0)` per le medie delle feature.
2. `batch.sum(dim=1).argmax()` per l'esempio migliore.
3. `(batch - means).flatten().tolist()` poi arrotonda.

## Test names
- Riepilogo
