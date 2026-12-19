---
id: swift-ex-inventory
title: Lista di riordino
---
## Description
Scrivi `func restock(_ stock: [String: Int], minimum: Int) -> [String]` che restituisca i nomi dei prodotti la cui quantità è **sotto** `minimum`, formattati come `"nome (qta)"` e ordinati per quantità crescente, poi per nome.

## Objective
Filtrare un dizionario, ordinare con una closure e trasformare in stringhe.

## Explanation
Filtrare un dizionario produce coppie chiave–valore. Confrontare le tuple `(value, key)` ordina per quantità e poi alfabeticamente in un'unica espressione, e `map` formatta ogni coppia.

## Hints
1. `stock.filter { $0.value < minimum }` tiene gli articoli scarsi.
2. Le tuple si confrontano elemento per elemento: `($0.value, $0.key) < ($1.value, $1.key)`.
3. Costruisci le stringhe con l'interpolazione dentro `map`.

## Test names
- Scorte basse
- Niente da riordinare
