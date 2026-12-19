---
id: sql-ex-group-by
title: Products per category
kind: write
difficulty: beginner
runtime: sqlite
dataset: shop
lesson: sql-aggregates
skills: sql-aggregate
---
## Description
For each product `category`, show the category, the number of products (`products`) and the average price rounded to 2 decimals (`avg_price`). Only include categories with **at least 3** products.

## Objective
Aggregate with GROUP BY and filter groups with HAVING.

## Starter
```sql
-- Write your query here
```

## Solution
```sql
SELECT category, COUNT(*) AS products, ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY category
HAVING COUNT(*) >= 3;
```

## Explanation
`GROUP BY category` creates one group per category; `COUNT(*)` and `AVG(price)` are computed per group; `HAVING` removes groups that are too small.

## Hints
1. Group the products: `GROUP BY category`.
2. Select `category, COUNT(*), ROUND(AVG(price), 2)` with aliases.
3. The "at least 3" condition is about groups, so it goes in `HAVING`.

## Tests
```test name="Categories with 3+ products"
```
