---
id: java-ex-orders
title: Statistiche degli ordini con gli stream
---
## Description
Ogni riga di input è `cliente,prodotto,importo` (l'importo ha due decimali). Salta le righe che non hanno esattamente tre campi o il cui importo non è un numero. Stampa il totale per cliente, dal più alto (parità in ordine alfabetico), con due decimali:

```text
Linus 1024.00
Grace 15.00
Ada 14.00
```

Poi stampa `skipped N` con il numero di righe non valide.

## Objective
Analizzare con le eccezioni, poi aggregare con gli stream e `Collectors.groupingBy`.

## Explanation
`NumberFormatException` è una sottoclasse di `IllegalArgumentException`, quindi un solo `catch` gestisce sia i numeri non validi sia il numero sbagliato di campi. `groupingBy` + `summingDouble` costruisce i totali; ordinare le voci per valore (al contrario) e poi per chiave dà l'ordine richiesto.

## Hints
1. Dividi ogni riga con `line.split(",")` e controlla `parts.length == 3`.
2. `Double.parseDouble` lancia `NumberFormatException` per gli importi non validi: catturala e conta.
3. `Collectors.groupingBy(Order::customer, Collectors.summingDouble(Order::amount))`, poi ordina le voci.

## Test names
- Totali
- Parità
