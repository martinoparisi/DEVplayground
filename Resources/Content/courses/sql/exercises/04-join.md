---
id: sql-ex-join
title: Revenue per customer
kind: write
difficulty: intermediate
runtime: sqlite
dataset: shop
lesson: sql-joins
skills: sql-join, sql-aggregate
ordered: true
---
## Description
For every customer who placed at least one **non-cancelled** order, show their `name` and their total spending as `spent` (sum of `quantity * unit_price`, rounded to 2 decimals). Sort by `spent` from highest to lowest.

## Objective
Join three tables and aggregate the result.

## Starter
```sql
-- customers → orders → order_items
```

## Solution
```sql
SELECT c.name, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS spent
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY c.id, c.name
ORDER BY spent DESC;
```

## Explanation
Two joins connect each order line to its order and customer. Filtering cancelled orders happens before grouping (WHERE); grouping by customer then sums each customer's lines.

## Hints
1. `FROM customers AS c JOIN orders AS o ON o.customer_id = c.id JOIN order_items AS oi ON oi.order_id = o.id`.
2. Exclude cancelled orders with `WHERE o.status <> 'cancelled'`.
3. `GROUP BY c.id, c.name`, then `ORDER BY spent DESC`.

## Tests
```test name="Spending per customer, highest first"
```
