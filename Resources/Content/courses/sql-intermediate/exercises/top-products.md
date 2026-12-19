---
id: sql2-ex-top-products
title: Best sellers per category
kind: write
difficulty: intermediate
runtime: sqlite
dataset: shop
lesson: sql2-ranking
skills: sql2-windows
ordered: true
---
## Description
For each category, list the products with the most **units sold** in orders that are not cancelled, ranked within their category with `RANK()` (most units first). Keep only positions 1 and 2 — ties may produce more rows. Return `category`, `product`, `units` and `pos`, ordered by category, position and product name. Products never sold don't appear.

## Objective
Rank within groups and filter on the rank.

## Starter
```sql
SELECT p.category, p.name AS product, SUM(oi.quantity) AS units
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
GROUP BY p.id
ORDER BY p.category, units DESC;
```

## Solution
```sql
WITH sales AS (
    SELECT p.category,
           p.name AS product,
           SUM(oi.quantity) AS units,
           RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity) DESC) AS pos
    FROM order_items AS oi
    JOIN orders AS o ON o.id = oi.order_id
    JOIN products AS p ON p.id = oi.product_id
    WHERE o.status <> 'cancelled'
    GROUP BY p.id
)
SELECT category, product, units, pos
FROM sales
WHERE pos <= 2
ORDER BY category, pos, product;
```

## Explanation
`RANK() OVER (PARTITION BY category ORDER BY SUM(quantity) DESC)` restarts the ranking in every category and is computed after `GROUP BY`, so it can rank the aggregated units. Window functions can't be filtered in the same `WHERE`, hence the CTE.

## Hints
1. Join `orders` to exclude cancelled ones, then `GROUP BY p.id` to get units per product.
2. Add `RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity) DESC) AS pos`.
3. Wrap it in a CTE and keep `WHERE pos <= 2`.

## Tests
```test name="Top two per category"
```
