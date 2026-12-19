---
id: pg-ex-top-products
title: I prodotti migliori per categoria
---
## Description
Usando il dataset del negozio, trova i **due prodotti più venduti di ogni categoria per incasso** (`quantity * unit_price` sugli ordini **non annullati**). Restituisci `category, name, revenue, position` dove `position` vale 1 o 2 (usa `row_number()`; risolvi le parità di incasso con il nome del prodotto), ordinati per `category` e poi per `position`.

I prodotti mai venduti non compaiono.

## Objective
Combinare una CTE, un'aggregazione e una funzione finestra.

## Explanation
La prima CTE calcola l'incasso per prodotto (escludendo gli ordini annullati); la seconda numera i prodotti dentro ogni categoria. Il filtro su `position` deve avvenire in una query esterna perché le funzioni finestra vengono eseguite dopo il `WHERE`.

## Hints
1. Collega `orders` per escludere `status = 'cancelled'`.
2. `row_number() OVER (PARTITION BY category ORDER BY revenue DESC, name)`.
3. Filtra `position <= 2` in una query esterna.

## Test names
- I primi due per categoria
