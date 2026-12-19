---
id: sql2-ex-loyal-customers
title: Customers with a clean record
kind: write
difficulty: intermediate
runtime: sqlite
dataset: shop
lesson: sql2-exists
skills: sql2-exists
ordered: true
---
## Description
Find the customers who have **at least one delivered order** and **no pending or cancelled order**. Return `name` and `city`, ordered by name. Use `EXISTS` / `NOT EXISTS`.

## Objective
Express existence conditions with correlated subqueries.

## Starter
```sql
SELECT c.name, c.city
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
WHERE o.status = 'delivered'
ORDER BY c.name;
```

## Solution
```sql
SELECT c.name, c.city
FROM customers AS c
WHERE EXISTS (
          SELECT 1 FROM orders AS o
          WHERE o.customer_id = c.id AND o.status = 'delivered'
      )
  AND NOT EXISTS (
          SELECT 1 FROM orders AS o
          WHERE o.customer_id = c.id AND o.status IN ('pending', 'cancelled')
      )
ORDER BY c.name;
```

## Explanation
A join produces one row per matching order — duplicates for repeat buyers, and no way to say "none". Two correlated subqueries ask exactly the two questions: does a delivered order exist, and does a pending or cancelled one not exist.

## Hints
1. Don't join: filter `customers` with conditions on their orders.
2. `EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id AND o.status = 'delivered')`.
3. Add `AND NOT EXISTS (...)` with `o.status IN ('pending', 'cancelled')`.

## Tests
```test name="Clean record"
```
