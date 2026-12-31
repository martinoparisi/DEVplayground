---
id: sql-ex-no-orders
title: Clienti che non hanno mai ordinato
---
## Description
Elenca `name` ed `email` dei clienti che **non hanno nessun ordine**.

## Objective
Usare LEFT JOIN per trovare relazioni mancanti.

## Explanation
Un LEFT JOIN tiene ogni cliente; i clienti senza ordini ricevono NULL nelle colonne dell'ordine, che `WHERE o.id IS NULL` seleziona. `NOT EXISTS` con una subquery è una soluzione altrettanto valida.

## Hints
1. Un inner join scarterebbe proprio i clienti che stai cercando.
2. `customers LEFT JOIN orders ON orders.customer_id = customers.id`.
3. Tieni le righe in cui manca la parte dell'ordine: `WHERE o.id IS NULL`.

## Test names
- Clienti senza ordini
