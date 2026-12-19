---
id: sql-proj-report-1
title: "Sales report 1/3: best customers"
kind: project
difficulty: intermediate
runtime: sqlite
project: sql-proj-sales-report
dataset: shop
ordered: true
skills: sql-join, sql-aggregate
---
## Description
List every customer who has at least one **non-cancelled** order with:

- `name`;
- `orders`: the number of distinct non-cancelled orders;
- `revenue`: the sum of `quantity * unit_price` of their order items, rounded to 2 decimals.

Order by revenue (highest first), then by name.

## Objective
Join four tables, filter before aggregating and count distinct values.

## Starter
```sql
SELECT c.name, COUNT(*) AS orders
FROM customers c
JOIN orders o ON o.customer_id = c.id
GROUP BY c.name;
```

## Solution
```sql
SELECT c.name,
       COUNT(DISTINCT o.id) AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM customers c
JOIN orders o ON o.customer_id = c.id
JOIN order_items oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY c.id, c.name
ORDER BY revenue DESC, c.name;
```

## Explanation
Joining `order_items` multiplies rows (one per item), so `COUNT(DISTINCT o.id)` counts orders correctly. Filtering cancelled orders in `WHERE` removes them before aggregation.

## Hints
1. Join customers → orders → order_items.
2. `WHERE o.status <> 'cancelled'` before `GROUP BY`.
3. `COUNT(DISTINCT o.id)` and `ROUND(SUM(oi.quantity * oi.unit_price), 2)`.

## Tests
```test name="Customer ranking"
```
