---
id: sql-ex-filter
title: Libri economici, dal meno caro
---
## Description
Elenca `name` e `price` dei prodotti della categoria **Books** che costano **meno di 35**, ordinati dal più economico al più caro.

## Objective
Combinare condizioni WHERE e ORDER BY.

## Explanation
Entrambe le condizioni devono valere, quindi si uniscono con `AND`. `ORDER BY price` ordina in modo crescente per default; i test controllano l'ordine.

## Hints
1. Filtra con `WHERE category = 'Books'` — le stringhe usano gli apici singoli.
2. Aggiungi la seconda condizione con `AND price < 35`.
3. Termina con `ORDER BY price`.

## Test names
- Libri sotto 35, ordinati
