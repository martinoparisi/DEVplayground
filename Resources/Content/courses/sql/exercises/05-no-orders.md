---
id: sql-ex-no-orders
title: Customers who never ordered
kind: write
difficulty: intermediate
runtime: sqlite
dataset: shop
lesson: sql-joins
skills: sql-join
---
## Description
List the `name` and `email` of customers who have **no orders at all**.

## Objective
Use LEFT JOIN to find missing relationships.

## Starter
```sql
-- Write your query here
```

## Solution
```sql
SELECT c.name, c.email
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE o.id IS NULL;
```

## Explanation
A LEFT JOIN keeps every customer; customers without orders get NULL in the order columns, which `WHERE o.id IS NULL` selects. `NOT EXISTS` with a subquery is an equally good solution.

## Hints
1. An inner join would drop exactly the customers you are looking for.
2. `customers LEFT JOIN orders ON orders.customer_id = customers.id`.
3. Keep the rows where the order side is missing: `WHERE o.id IS NULL`.

## Tests
```test name="Customers without orders"
```
