---
id: sql-ex-select
title: Catalogo prodotti con IVA
---
## Description
Elenca per ogni prodotto `name`, `price` e il prezzo IVA 22% inclusa in una colonna chiamata `price_with_vat`, arrotondato a 2 decimali.

L'ordine delle righe non conta.

## Objective
Selezionare colonne ed espressioni calcolate con un nome.

## Explanation
Le espressioni possono comparire nell'elenco della SELECT; `ROUND(x, 2)` tiene due decimali e `AS` dà il nome alla colonna.

## Hints
1. Inizia con `SELECT name, price FROM products;`.
2. Aggiungi una terza espressione: `price * 1.22`.
3. Racchiudila in `ROUND(..., 2)` e aggiungi `AS price_with_vat`.

## Test names
- Tutti i prodotti con IVA
