---
id: pg-ex-upsert
title: Restock with an upsert
kind: write
difficulty: intermediate
runtime: postgres
lesson: pg-performance
skills: pg-performance
ordered: true
---
## Description
The starter creates `stock(sku primary key, quantity, updated)`. A delivery arrives: `mug` +6, `pen` +20, `lamp` +2. Write **one** `INSERT … ON CONFLICT` statement that adds the delivered quantities to existing rows (setting `updated = true`) and inserts new SKUs (also `updated = true`). Then return all rows ordered by `sku`.

## Objective
Use ON CONFLICT with EXCLUDED to merge data atomically.

## Starter
```sql
CREATE TABLE stock (sku text PRIMARY KEY, quantity int NOT NULL CHECK (quantity >= 0), updated boolean NOT NULL DEFAULT false);
INSERT INTO stock (sku, quantity) VALUES ('mug', 4), ('pen', 10), ('cup', 7);

INSERT INTO stock (sku, quantity) VALUES ('lamp', 2);
SELECT * FROM stock ORDER BY sku;
```

## Solution
```sql
CREATE TABLE stock (sku text PRIMARY KEY, quantity int NOT NULL CHECK (quantity >= 0), updated boolean NOT NULL DEFAULT false);
INSERT INTO stock (sku, quantity) VALUES ('mug', 4), ('pen', 10), ('cup', 7);

INSERT INTO stock (sku, quantity, updated) VALUES ('mug', 6, true), ('pen', 20, true), ('lamp', 2, true)
ON CONFLICT (sku) DO UPDATE
SET quantity = stock.quantity + EXCLUDED.quantity,
    updated = true;
SELECT * FROM stock ORDER BY sku;
```

## Explanation
Rows that conflict on the primary key are updated using `EXCLUDED` (the values you tried to insert); the others are inserted. One statement, no race between "check" and "write".

## Hints
1. Insert all three deliveries in one `VALUES` list.
2. `ON CONFLICT (sku) DO UPDATE SET quantity = stock.quantity + EXCLUDED.quantity, updated = true`.
3. `cup` must stay untouched.

## Tests
```test name="Merged stock"
```
