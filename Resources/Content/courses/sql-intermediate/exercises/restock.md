---
id: sql2-ex-restock
title: Applying a delivery with an upsert
kind: write
difficulty: intermediate
runtime: sqlite
dataset: shop
lesson: sql2-upsert
skills: sql2-modify
ordered: true
---
## Description
A stationery delivery arrived: product 12 (`Notebook (dotted)`, 100 units, new price 6.90), product 14 (`Sticky notes`, 50 units, price 3.20) and a new product 15 (`Whiteboard markers`, 30 units, price 7.80), all in category `Stationery`. Write **one** `INSERT … ON CONFLICT` statement that inserts new products and, for existing ones, **adds** the delivered units to the stock and sets the delivered price. The statement must end with `RETURNING id, name, price, stock`.

## Objective
Insert-or-update in one statement and read back the result.

## Starter
```sql
INSERT INTO products (id, name, category, price, stock) VALUES
    (12, 'Notebook (dotted)', 'Stationery', 6.90, 100),
    (14, 'Sticky notes', 'Stationery', 3.20, 50),
    (15, 'Whiteboard markers', 'Stationery', 7.80, 30);
```

## Solution
```sql
INSERT INTO products (id, name, category, price, stock) VALUES
    (12, 'Notebook (dotted)', 'Stationery', 6.90, 100),
    (14, 'Sticky notes', 'Stationery', 3.20, 50),
    (15, 'Whiteboard markers', 'Stationery', 7.80, 30)
ON CONFLICT (id) DO UPDATE SET
    stock = stock + excluded.stock,
    price = excluded.price
RETURNING id, name, price, stock;
```

## Explanation
The plain `INSERT` fails on the existing ids. `ON CONFLICT (id) DO UPDATE` turns those collisions into updates, where `stock` is the current value and `excluded.stock` the delivered quantity. `RETURNING` reports the final state of every affected row in the same round trip.

## Hints
1. Keep the `INSERT … VALUES`; add `ON CONFLICT (id) DO UPDATE SET …`.
2. `stock = stock + excluded.stock, price = excluded.price`.
3. Finish with `RETURNING id, name, price, stock`.

## Tests
```test name="RETURNING rows"
```
```test name="Stationery after the delivery"
@@query
SELECT id, name, price, stock FROM products WHERE category = 'Stationery' ORDER BY id;
```
