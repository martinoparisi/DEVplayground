---
id: sql2-ex-top-products
title: I più venduti per categoria
---
## Description
Per ogni categoria, elenca i prodotti con più **unità vendute** negli ordini non annullati, classificati all'interno della loro categoria con `RANK()` (dalle unità più alte). Tieni solo le posizioni 1 e 2 — le parità possono produrre più righe. Restituisci `category`, `product`, `units` e `pos`, ordinati per categoria, posizione e nome del prodotto. I prodotti mai venduti non compaiono.

## Objective
Classificare all'interno dei gruppi e filtrare sulla posizione.

## Explanation
`RANK() OVER (PARTITION BY category ORDER BY SUM(quantity) DESC)` fa ripartire la classifica in ogni categoria e viene calcolato dopo il `GROUP BY`, quindi può classificare le unità aggregate. Le funzioni finestra non si possono filtrare nello stesso `WHERE`, da qui la CTE.

## Hints
1. Collega `orders` per escludere quelli annullati, poi `GROUP BY p.id` per avere le unità per prodotto.
2. Aggiungi `RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity) DESC) AS pos`.
3. Racchiudilo in una CTE e tieni `WHERE pos <= 2`.

## Test names
- I primi due per categoria
