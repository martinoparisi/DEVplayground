---
id: pg-ex-top-products
title: Top products per category
kind: write
difficulty: intermediate
runtime: postgres
lesson: pg-analytics
skills: pg-analytics
dataset: shop
ordered: true
---
## Description
Using the shop dataset, find the **two best-selling products of each category by revenue** (`quantity * unit_price` over orders that are **not cancelled**). Return `category, name, revenue, position` where `position` is 1 or 2 (use `row_number()`; break revenue ties by product name), ordered by `category` then `position`.

Products that were never sold don't appear.

## Objective
Combine a CTE, aggregation and a window function.

## Starter
```sql
SELECT p.category, p.name, sum(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON p.id = oi.product_id
GROUP BY p.category, p.name
ORDER BY revenue DESC;
```

## Solution
```sql
WITH revenue AS (
    SELECT p.category, p.name, sum(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN orders o ON o.id = oi.order_id
    JOIN products p ON p.id = oi.product_id
    WHERE o.status <> 'cancelled'
    GROUP BY p.category, p.name
),
ranked AS (
    SELECT category, name, revenue,
           row_number() OVER (PARTITION BY category ORDER BY revenue DESC, name) AS position
    FROM revenue
)
SELECT category, name, revenue, position
FROM ranked
WHERE position <= 2
ORDER BY category, position;
```

## Explanation
The first CTE computes revenue per product (excluding cancelled orders); the second numbers products within each category. Filtering on `position` must happen in an outer query because window functions run after `WHERE`.

## Hints
1. Join `orders` to exclude `status = 'cancelled'`.
2. `row_number() OVER (PARTITION BY category ORDER BY revenue DESC, name)`.
3. Filter `position <= 2` in an outer query.

## Tests
```test name="Top two per category"
```
