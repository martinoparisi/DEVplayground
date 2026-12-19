---
id: sql-ex-above-average
title: Big spenders
kind: write
difficulty: advanced
runtime: sqlite
dataset: shop
lesson: sql-subqueries
skills: sql-advanced, sql-join, sql-aggregate
---
## Description
Find customers whose total spending on **delivered** orders is **above the average** total spending of customers with delivered orders. Return `name` and `spent` (rounded to 2 decimals).

Hint: compute each customer's spending first, then compare against the average of those totals.

## Objective
Structure a multi-step question with a CTE or subquery.

## Starter
```sql
-- WITH spend AS (...)
-- SELECT ...
```

## Solution
```sql
WITH spend AS (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS spent
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id
)
SELECT c.name, ROUND(s.spent, 2) AS spent
FROM spend AS s
JOIN customers AS c ON c.id = s.customer_id
WHERE s.spent > (SELECT AVG(spent) FROM spend);
```

## Explanation
The CTE computes one total per customer. Comparing each total with `(SELECT AVG(spent) FROM spend)` uses the same intermediate result twice — exactly what CTEs make easy.

## Hints
1. Step 1: total per customer from delivered orders (join orders and order_items, GROUP BY customer).
2. Name that result with `WITH spend AS (...)`.
3. Join `spend` with `customers` and keep rows where `spent > (SELECT AVG(spent) FROM spend)`.

## Tests
```test name="Customers above the average"
```
