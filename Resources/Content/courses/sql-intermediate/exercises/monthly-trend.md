---
id: sql2-ex-monthly-trend
title: Monthly revenue trend
kind: write
difficulty: intermediate
runtime: sqlite
dataset: shop
lesson: sql2-running
skills: sql2-windows
ordered: true
---
## Description
For each month with orders that are not cancelled, return `month` (`YYYY-MM`), `revenue` (rounded to 2 decimals), `running_total` (revenue of that month and all earlier ones, rounded) and `change` compared with the previous month in the list (rounded; `NULL` for the first month). Order by month.

## Objective
Combine a running total and LAG in one report.

## Starter
```sql
SELECT strftime('%Y-%m', o.ordered_on) AS month,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY month
ORDER BY month;
```

## Solution
```sql
WITH monthly AS (
    SELECT strftime('%Y-%m', o.ordered_on) AS month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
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
Aggregating per month first gives one row per month; window functions then work on those rows. `SUM(...) OVER (ORDER BY month)` accumulates and `LAG` fetches the previous month's revenue. Rounding happens only at the end, so no rounding errors accumulate in the running total.

## Hints
1. A CTE with one row per month: `strftime('%Y-%m', ordered_on)` and the unrounded revenue, without cancelled orders.
2. `SUM(revenue) OVER (ORDER BY month)` is the running total.
3. `revenue - LAG(revenue) OVER (ORDER BY month)` is the change; round each column at the end.

## Tests
```test name="Trend"
```
