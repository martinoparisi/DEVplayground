---
id: sql2-ex-calendar
title: Sign-ups calendar
kind: write
difficulty: advanced
runtime: sqlite
dataset: shop
lesson: sql2-recursive
skills: sql2-cte, sql2-windows
ordered: true
---
## Description
Build a report with **every month of 2025** (`2025-01` … `2025-12`), even months without sign-ups. Columns: `month`, `new_customers` (customers whose `joined_on` falls in that month, 0 if none) and `total_customers` (all customers who joined up to the end of that month). Order by month.

## Objective
Generate a calendar with a recursive CTE and fill the gaps.

## Starter
```sql
SELECT strftime('%Y-%m', joined_on) AS month, COUNT(*) AS new_customers
FROM customers
GROUP BY month
ORDER BY month;
```

## Solution
```sql
WITH RECURSIVE months(first_day) AS (
    SELECT '2025-01-01'
    UNION ALL
    SELECT date(first_day, '+1 month') FROM months WHERE first_day < '2025-12-01'
),
signups AS (
    SELECT strftime('%Y-%m', joined_on) AS month, COUNT(*) AS n
    FROM customers
    GROUP BY month
)
SELECT strftime('%Y-%m', m.first_day) AS month,
       COALESCE(s.n, 0) AS new_customers,
       SUM(COALESCE(s.n, 0)) OVER (ORDER BY m.first_day) AS total_customers
FROM months AS m
LEFT JOIN signups AS s ON s.month = strftime('%Y-%m', m.first_day)
ORDER BY month;
```

## Explanation
The recursive CTE produces twelve first-of-month dates; the `LEFT JOIN` keeps every month even without sign-ups, and `COALESCE` turns the missing counts into 0. A running `SUM` over the calendar gives the cumulative number of customers.

## Hints
1. Anchor `SELECT '2025-01-01'`, recursive step `date(first_day, '+1 month')` while `first_day < '2025-12-01'`.
2. `LEFT JOIN` the monthly sign-up counts on `strftime('%Y-%m', first_day)`.
3. `COALESCE(n, 0)` for empty months and `SUM(...) OVER (ORDER BY first_day)` for the total.

## Tests
```test name="Twelve months"
```
