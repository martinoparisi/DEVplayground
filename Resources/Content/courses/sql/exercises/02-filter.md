---
id: sql-ex-filter
title: Affordable books, cheapest first
kind: write
difficulty: beginner
runtime: sqlite
dataset: shop
lesson: sql-filtering
skills: sql-filter
ordered: true
---
## Description
List the `name` and `price` of products in the **Books** category that cost **less than 35**, sorted from cheapest to most expensive.

## Objective
Combine WHERE conditions and ORDER BY.

## Starter
```sql
-- Write your query here
```

## Solution
```sql
SELECT name, price
FROM products
WHERE category = 'Books' AND price < 35
ORDER BY price;
```

## Explanation
Both conditions must hold, so they are joined with `AND`. `ORDER BY price` sorts ascending by default; the order is checked by the tests.

## Hints
1. Filter with `WHERE category = 'Books'` — strings use single quotes.
2. Add the second condition with `AND price < 35`.
3. Finish with `ORDER BY price`.

## Tests
```test name="Books under 35, sorted"
```
