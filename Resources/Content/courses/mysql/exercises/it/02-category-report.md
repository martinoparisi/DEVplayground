---
id: my-ex-category-report
title: Report per categoria
---
## Description
Per ogni categoria di prodotto restituisci:

- `category`;
- `products`: il numero di prodotti;
- `low_stock`: quanti hanno `stock < 20`;
- `names`: i nomi dei prodotti in ordine alfabetico, separati da `, `.

Ordina per `products` decrescente, poi per `category`.

## Objective
Usare COUNT, l'aggregazione condizionale e GROUP_CONCAT.

## Explanation
`SUM(IF(...))` conta le righe che soddisfano la condizione, e `GROUP_CONCAT` con `ORDER BY` e un separatore personalizzato produce un elenco leggibile per categoria.

## Hints
1. `SUM(IF(stock < 20, 1, 0))` conta i prodotti con poche scorte.
2. `GROUP_CONCAT(name ORDER BY name SEPARATOR ', ')`.
3. Ordina con `ORDER BY products DESC, category`.

## Test names
- Report
