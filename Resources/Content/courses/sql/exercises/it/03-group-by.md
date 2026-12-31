---
id: sql-ex-group-by
title: Prodotti per categoria
---
## Description
Per ogni `category` di prodotto, mostra la categoria, il numero di prodotti (`products`) e il prezzo medio arrotondato a 2 decimali (`avg_price`). Includi solo le categorie con **almeno 3** prodotti.

## Objective
Aggregare con GROUP BY e filtrare i gruppi con HAVING.

## Explanation
`GROUP BY category` crea un gruppo per categoria; `COUNT(*)` e `AVG(price)` vengono calcolati per gruppo; `HAVING` toglie i gruppi troppo piccoli.

## Hints
1. Raggruppa i prodotti: `GROUP BY category`.
2. Seleziona `category, COUNT(*), ROUND(AVG(price), 2)` con gli alias.
3. La condizione «almeno 3» riguarda i gruppi, quindi va in `HAVING`.

## Test names
- Categorie con 3+ prodotti
