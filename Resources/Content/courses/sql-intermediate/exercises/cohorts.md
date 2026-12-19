---
id: sql2-ex-cohorts
title: Time to first order
kind: write
difficulty: intermediate
runtime: sqlite
dataset: shop
lesson: sql2-dates
skills: sql2-functions
ordered: true
---
## Description
For every customer who placed at least one order, return `name`, `cohort` (the month they joined, `YYYY-MM`), `days_to_first_order` (whole days between `joined_on` and their first order) and `orders` (how many orders they placed). Keep only customers whose first order came **within 60 days** of joining. Order by `days_to_first_order`, then name.

## Objective
Compute intervals and group by period with date functions.

## Starter
```sql
SELECT c.name, c.joined_on, MIN(o.ordered_on) AS first_order
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id;
```

## Solution
```sql
SELECT c.name,
       strftime('%Y-%m', c.joined_on) AS cohort,
       CAST(julianday(MIN(o.ordered_on)) - julianday(c.joined_on) AS INTEGER) AS days_to_first_order,
       COUNT(o.id) AS orders
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
HAVING days_to_first_order <= 60
ORDER BY days_to_first_order, c.name;
```

## Explanation
`MIN(o.ordered_on)` is the first order because ISO dates sort chronologically. Subtracting two `julianday` values gives days, and `CAST(... AS INTEGER)` makes them whole. The 60-day filter applies to an aggregate, so it belongs in `HAVING`, which may use the column alias in SQLite.

## Hints
1. `GROUP BY c.id` with `MIN(o.ordered_on)` as the first order.
2. `julianday(MIN(o.ordered_on)) - julianday(c.joined_on)`, cast to `INTEGER`.
3. Filter aggregated values with `HAVING`, not `WHERE`.

## Tests
```test name="Fast starters"
```
