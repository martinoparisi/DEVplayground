---
id: sql2-ex-order-sizes
title: Fasce di dimensione degli ordini
---
## Description
Classifica ogni ordine **non annullato** in base al suo valore totale (`quantity × unit_price` sommato sui suoi articoli): `small` sotto 50, `medium` da 50 a meno di 200, `large` da 200 in su. Restituisci `size`, il numero di `orders` e il loro `revenue` (arrotondato a 2 decimali), nell'ordine small, medium, large.

## Objective
Classificare le righe con CASE e aggregare per classe.

## Explanation
La prima CTE calcola un totale per ordine; la seconda etichetta ogni totale con `CASE`, i cui rami vengono provati dall'alto in basso, quindi a ciascuno basta un limite inferiore. Ordinare per un'espressione `CASE` impone l'ordine di business small → medium → large invece di quello alfabetico.

## Hints
1. Parti dai totali degli ordini, escludendo `status = 'cancelled'`.
2. `CASE WHEN total < 50 THEN 'small' WHEN total < 200 THEN 'medium' ELSE 'large' END`.
3. `ORDER BY CASE size WHEN 'small' THEN 1 WHEN 'medium' THEN 2 ELSE 3 END`.

## Test names
- Fasce
