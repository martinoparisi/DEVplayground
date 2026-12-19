---
id: sql-ex-join
title: Incasso per cliente
---
## Description
Per ogni cliente che ha fatto almeno un ordine **non annullato**, mostra il suo `name` e la spesa totale come `spent` (somma di `quantity * unit_price`, arrotondata a 2 decimali). Ordina per `spent` dal più alto al più basso.

## Objective
Unire tre tabelle e aggregare il risultato.

## Explanation
Due join collegano ogni riga d'ordine al suo ordine e al suo cliente. Il filtro sugli ordini annullati avviene prima del raggruppamento (WHERE); il raggruppamento per cliente somma poi le righe di ciascuno.

## Hints
1. `FROM customers AS c JOIN orders AS o ON o.customer_id = c.id JOIN order_items AS oi ON oi.order_id = o.id`.
2. Escludi gli ordini annullati con `WHERE o.status <> 'cancelled'`.
3. `GROUP BY c.id, c.name`, poi `ORDER BY spent DESC`.

## Test names
- Spesa per cliente, dalla più alta
