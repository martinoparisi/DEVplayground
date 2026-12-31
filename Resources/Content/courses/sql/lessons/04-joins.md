## Why data lives in several tables

An order belongs to a customer. Instead of copying the customer's name and email into every order (and having to update them all when the email changes), `orders.customer_id` stores the customer's **id**. To answer "who placed order 4?", you **join** the tables on that relationship.

## INNER JOIN

```sql dataset=shop
SELECT o.id AS order_id, o.ordered_on, c.name
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
ORDER BY o.id;
```

- `JOIN` (short for `INNER JOIN`) pairs each order with the customer whose `id` matches.
- `ON` states the matching condition.
- Table **aliases** (`o`, `c`) keep column references short and unambiguous — both tables have an `id` column.

An inner join keeps only rows with a match on both sides.

## LEFT JOIN

`LEFT JOIN` keeps **every** row of the left table, filling the right side with NULL when there is no match. That makes it the tool for "which X have no Y?":

```sql dataset=shop
SELECT c.name, COUNT(o.id) AS orders
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id, c.name
ORDER BY orders DESC, c.name;
```

`COUNT(o.id)` counts only matched orders, so customers without orders show 0. Adding `WHERE o.id IS NULL` (without grouping) lists exactly the customers who never ordered.

## Joining several tables

Order lines connect orders with products. Chaining joins answers richer questions — what did each customer buy?

```sql dataset=shop
SELECT c.name AS customer, p.name AS product, oi.quantity
FROM order_items AS oi
JOIN orders    AS o ON o.id = oi.order_id
JOIN customers AS c ON c.id = o.customer_id
JOIN products  AS p ON p.id = oi.product_id
WHERE o.status <> 'cancelled'
ORDER BY c.name, p.name;
```

Combined with grouping, joins produce reports:

```sql dataset=shop
SELECT p.category, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
GROUP BY p.category
ORDER BY revenue DESC;
```

> [!MISTAKE] Forgetting the ON condition
> A join without a correct `ON` (or `CROSS JOIN`) pairs every row with every other row: 10 customers × 12 orders = 120 meaningless rows. If a result is suspiciously large, check the join conditions.

```quiz id=sql-join-q1 type=single skill=sql-join
? Which join lists all products, including those never ordered?
- `products JOIN order_items ON …`
+ `products LEFT JOIN order_items ON …`
- `order_items LEFT JOIN products ON …`
> The table whose rows must all appear goes on the left of a LEFT JOIN.
```

```quiz id=sql-join-q2 type=single skill=sql-join
? After `customers LEFT JOIN orders`, what is `orders.id` for a customer with no orders?
+ `NULL`
- `0`
- The customer's id
- The row is removed
> Unmatched right-side columns are NULL.
```

```quiz id=sql-join-q3 type=multiple skill=sql-join
? Why use table aliases like `c` and `o`? Select all that apply.
+ Shorter column references
+ They disambiguate columns with the same name, like `id`
- They make the query run in parallel
> Aliases are about readability and unambiguity.
```

```exercise
sql-ex-join
```

```exercise
sql-ex-no-orders
```

> [!SUMMARY]
> - Related tables reference each other by keys; `JOIN … ON` combines them.
> - `INNER JOIN` keeps matches; `LEFT JOIN` keeps every left row (NULLs when unmatched).
> - Chain joins for multi-table questions; always check the `ON` conditions.
