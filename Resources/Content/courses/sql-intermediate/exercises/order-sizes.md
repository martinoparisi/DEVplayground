---
id: sql2-ex-order-sizes
title: Order size buckets
kind: write
difficulty: intermediate
runtime: sqlite
dataset: shop
lesson: sql2-case
skills: sql2-case
ordered: true
---
## Description
Classify every order that is **not cancelled** by its total value (`quantity × unit_price` summed over its items): `small` under 50, `medium` from 50 to under 200, `large` from 200 up. Return `size`, the number of `orders` and their `revenue` (rounded to 2 decimals), in the order small, medium, large.

## Objective
Classify rows with CASE and aggregate per class.

## Starter
```sql
-- Order totals first, then classify them with CASE
SELECT o.id, SUM(oi.quantity * oi.unit_price) AS total
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.id;
```

## Solution
```sql
WITH totals AS (
    SELECT o.id, SUM(oi.quantity * oi.unit_price) AS total
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.id
),
sized AS (
    SELECT total,
           CASE
               WHEN total < 50 THEN 'small'
               WHEN total < 200 THEN 'medium'
               ELSE 'large'
           END AS size
    FROM totals
)
SELECT size, COUNT(*) AS orders, ROUND(SUM(total), 2) AS revenue
FROM sized
GROUP BY size
ORDER BY CASE size WHEN 'small' THEN 1 WHEN 'medium' THEN 2 ELSE 3 END;
```

## Explanation
The first CTE computes one total per order; the second labels each total with `CASE`, whose branches are tried top to bottom so each only needs a lower bound. Sorting by a `CASE` expression imposes the business order small → medium → large instead of the alphabetical one.

## Hints
1. Start from the order totals, excluding `status = 'cancelled'`.
2. `CASE WHEN total < 50 THEN 'small' WHEN total < 200 THEN 'medium' ELSE 'large' END`.
3. `ORDER BY CASE size WHEN 'small' THEN 1 WHEN 'medium' THEN 2 ELSE 3 END`.

## Tests
```test name="Buckets"
```
