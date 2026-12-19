---
id: sql-ex-update
title: L'aumento dei prezzi è andato storto
---
## Description
La direzione ha chiesto di aumentare del 10% il prezzo dei prodotti **Electronics** (arrotondato a 2 decimali). L'istruzione qui sotto è stata eseguita così com'è… e ha cambiato ogni prodotto. Correggila in modo che cambino solo i prezzi di Electronics.

## Objective
Delimitare le modifiche con WHERE.

## Explanation
Senza `WHERE`, `UPDATE` tocca ogni riga. Eseguire prima `SELECT * FROM products WHERE category = 'Electronics'` mostra esattamente quali righe l'aggiornamento cambierà.

## Hints
1. Quale clausola decide quali righe cambia un UPDATE?
2. Aggiungi una condizione sulla colonna `category`.
3. `WHERE category = 'Electronics'`.

## Test names
- Prezzi dopo l'aggiornamento
