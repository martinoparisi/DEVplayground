---
id: sql-proj-report-1
title: "Report di vendita 1/3: i clienti migliori"
---
## Description
Elenca ogni cliente che ha almeno un ordine **non annullato** con:

- `name`;
- `orders`: il numero di ordini distinti non annullati;
- `revenue`: la somma di `quantity * unit_price` delle sue righe d'ordine, arrotondata a 2 decimali.

Ordina per incasso (dal più alto), poi per nome.

## Objective
Unire quattro tabelle, filtrare prima di aggregare e contare valori distinti.

## Explanation
Unire `order_items` moltiplica le righe (una per articolo), quindi `COUNT(DISTINCT o.id)` conta correttamente gli ordini. Filtrare gli ordini annullati nel `WHERE` li toglie prima dell'aggregazione.

## Hints
1. Unisci customers → orders → order_items.
2. `WHERE o.status <> 'cancelled'` prima del `GROUP BY`.
3. `COUNT(DISTINCT o.id)` e `ROUND(SUM(oi.quantity * oi.unit_price), 2)`.

## Test names
- Classifica dei clienti
