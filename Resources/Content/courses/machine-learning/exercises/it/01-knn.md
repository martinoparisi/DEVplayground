---
id: ml-ex-knn
title: k-nearest neighbours da zero
---
## Description
Scrivi `predict(train, point, k)` dove `train` è una lista di coppie `((x, y), label)`. Restituisci l'etichetta di maggioranza tra i `k` esempi di addestramento più vicini a `point` (distanza euclidea). Le parità nel voto si risolvono scegliendo, tra le etichette in parità, quella del **singolo esempio più vicino**.

Poi scrivi `accuracy(train, test, k)` che restituisca la frazione (0–1, arrotondata a 2 decimali) di esempi di test previsti correttamente.

## Objective
Implementare un classificatore completo (minuscolo) e valutarlo.

## Explanation
Ordinare per distanza dà i vicini in ordine, quindi percorrerli dal più vicino trova l'etichetta che risolve la parità. L'accuratezza confronta le previsioni con le etichette note su dati che il modello non ha visto.

## Hints
1. `sorted(train, key=lambda e: math.dist(point, e[0]))[:k]`.
2. Conta le etichette con `collections.Counter`.
3. Per le parità, restituisci la prima etichetta (in ordine di vicinanza) il cui conteggio è uguale al massimo.

## Test names
- Previsioni e accuratezza
