---
id: sql-ex-select
title: Product catalogue with VAT
kind: write
difficulty: beginner
runtime: sqlite
dataset: shop
lesson: sql-select
skills: sql-select
---
## Description
List every product's `name`, `price`, and the price including 22% VAT as a column named `price_with_vat`, rounded to 2 decimals.

Row order doesn't matter.

## Objective
Select columns and computed, named expressions.

## Starter
```sql
-- Write your query here
```

## Solution
```sql
SELECT name, price, ROUND(price * 1.22, 2) AS price_with_vat
FROM products;
```

## Explanation
Expressions can appear in the select list; `ROUND(x, 2)` keeps two decimals and `AS` names the column.

## Hints
1. Start with `SELECT name, price FROM products;`.
2. Add a third expression: `price * 1.22`.
3. Wrap it in `ROUND(..., 2)` and add `AS price_with_vat`.

## Tests
```test name="All products with VAT"
```
