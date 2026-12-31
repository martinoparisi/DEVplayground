---
id: sql-proj-report-3
title: "Sales report 3/3: customer segments"
kind: project
difficulty: advanced
runtime: sqlite
project: sql-proj-sales-report
dataset: shop
ordered: true
skills: sql-advanced, sql-join
---
## Description
Classify **every** customer (including those without orders):

| Segment | Rule (checked in this order) |
|---------|------------------------------|
| `inactive` | no non-cancelled orders |
| `vip` | revenue ≥ 300 |
| `at risk` | last non-cancelled order before `2025-06-01` |
| `regular` | everyone else |

Return `name`, `revenue` (0 for inactive customers, rounded to 2 decimals) and `segment`, ordered by revenue descending, then name.

## Objective
Combine a CTE, a LEFT JOIN, COALESCE and CASE into a business report.

## Starter
```sql
WITH monthly AS (
    SELECT substr(o.ordered_on, 1, 7) AS month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY month
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total,
       ROUND(revenue - LAG(revenue) OVER (ORDER BY month), 2) AS change
FROM monthly
ORDER BY month;
```

## Solution
```sql
WITH spend AS (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price) AS revenue,
           MAX(o.ordered_on) AS last_order
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT c.name,
       ROUND(COALESCE(s.revenue, 0), 2) AS revenue,
       CASE
           WHEN s.revenue IS NULL THEN 'inactive'
           WHEN s.revenue >= 300 THEN 'vip'
           WHEN s.last_order < '2025-06-01' THEN 'at risk'
           ELSE 'regular'
       END AS segment
FROM customers c
LEFT JOIN spend s ON s.customer_id = c.id
ORDER BY revenue DESC, c.name;
```

## Explanation
The CTE computes revenue and the latest order date per customer; the `LEFT JOIN` keeps customers without orders (their columns are `NULL`), `COALESCE` turns that into 0, and `CASE` applies the rules in priority order — the first matching `WHEN` wins.

## Hints
1. Aggregate per customer in a CTE: `SUM(...) AS revenue, MAX(ordered_on) AS last_order`.
2. `customers LEFT JOIN spend` keeps everyone.
3. Write the `CASE` branches in the order of the table.

## Tests
```test name="Segments"
```
