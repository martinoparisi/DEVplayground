---
id: sql-proj-report-2
title: "Sales report 2/3: monthly trend"
kind: project
difficulty: intermediate
runtime: sqlite
project: sql-proj-sales-report
dataset: shop
ordered: true
skills: sql-advanced
---
## Description
Build the monthly revenue trend (non-cancelled orders only). Return one row per month (`YYYY-MM`) with:

- `month`;
- `revenue` for that month;
- `running_total`: cumulative revenue up to and including that month;
- `change`: revenue minus the previous month's revenue (`NULL` for the first month).

Round the three money columns to 2 decimals, order by month. Use a CTE for the monthly totals and window functions (`SUM … OVER`, `LAG`) for the rest.

## Objective
Compute trends with a CTE and window functions.

## Starter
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

## Solution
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

## Explanation
The CTE aggregates once per month; window functions then look across those monthly rows without collapsing them: `SUM(...) OVER (ORDER BY month)` accumulates and `LAG` reads the previous row.

## Hints
1. `substr(ordered_on, 1, 7)` extracts `YYYY-MM`.
2. Aggregate per month in a `WITH monthly AS (...)`.
3. `SUM(revenue) OVER (ORDER BY month)` and `revenue - LAG(revenue) OVER (ORDER BY month)`.

## Tests
```test name="Monthly trend"
```
