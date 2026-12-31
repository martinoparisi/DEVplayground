---
id: kt-ex-sales-report
title: Report di vendita
---
## Description
Data una lista di `Sale(product, amount)`, scrivi `fun report(sales: List<Sale>): List<String>` che restituisca una riga per prodotto, formattata `prodotto: totale`, ordinata per totale (dal più alto) e poi per nome del prodotto. Salta le vendite con importo negativo.

## Objective
Combinare `filter`, `groupBy`, `sumOf` e l'ordinamento su più chiavi.

## Explanation
`groupBy` costruisce una map prodotto → vendite, `sumOf` fa il totale di ogni gruppo, e `compareByDescending(...).thenBy(...)` ordina su due chiavi.

## Hints
1. Prima filtra via gli importi negativi.
2. `groupBy { it.product }`, poi trasforma con `map` ogni voce in `product to total`.
3. Ordina con `sortedWith(compareByDescending<Pair<String, Int>> { it.second }.thenBy { it.first })`.

## Test names
- Report
- Totali diversi
