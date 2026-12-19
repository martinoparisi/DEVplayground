---
id: sql-ex-update
title: The price increase went wrong
kind: fix
difficulty: beginner
runtime: sqlite
dataset: shop
lesson: sql-modify
skills: sql-modify
---
## Description
Management asked to raise the price of **Electronics** products by 10% (rounded to 2 decimals). The statement below was run as written… and changed every product. Fix it so only Electronics prices change.

## Objective
Scope modifications with WHERE.

## Starter
```sql
UPDATE products
SET price = ROUND(price * 1.10, 2);
```

## Solution
```sql
UPDATE products
SET price = ROUND(price * 1.10, 2)
WHERE category = 'Electronics';
```

## Explanation
Without `WHERE`, `UPDATE` touches every row. Running `SELECT * FROM products WHERE category = 'Electronics'` first shows exactly which rows the update will change.

## Hints
1. Which clause decides which rows an UPDATE changes?
2. Add a condition on the `category` column.
3. `WHERE category = 'Electronics'`.

## Tests
```test name="Prices after the update"
SELECT id, price FROM products ORDER BY id;
```
