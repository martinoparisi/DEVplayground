---
id: sql2-ex-loyal-customers
title: Clienti con la fedina pulita
---
## Description
Trova i clienti che hanno **almeno un ordine consegnato** e **nessun ordine in attesa o annullato**. Restituisci `name` e `city`, ordinati per nome. Usa `EXISTS` / `NOT EXISTS`.

## Objective
Esprimere condizioni di esistenza con subquery correlate.

## Explanation
Un join produce una riga per ogni ordine corrispondente — duplicati per chi compra più volte, e nessun modo di dire «nessuno». Due subquery correlate fanno esattamente le due domande: esiste un ordine consegnato, e non ne esiste uno in attesa o annullato.

## Hints
1. Non fare join: filtra `customers` con condizioni sui loro ordini.
2. `EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id AND o.status = 'delivered')`.
3. Aggiungi `AND NOT EXISTS (...)` con `o.status IN ('pending', 'cancelled')`.

## Test names
- Fedina pulita
