## EXISTS: is there at least one?

`EXISTS (subquery)` is true when the subquery returns at least one row. It is usually **correlated**: the subquery refers to the outer row.

```sql dataset=shop
SELECT c.name
FROM customers AS c
WHERE EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.id AND o.status = 'pending'
)
ORDER BY c.name;
```

The `SELECT 1` doesn't matter: `EXISTS` only checks whether a row exists, and stops at the first one.

## Anti-joins: what is missing

"Customers who never ordered", "products never sold": these are **anti-joins**. `NOT EXISTS` expresses them directly; `LEFT JOIN … WHERE right.id IS NULL` is an equivalent pattern:

```sql dataset=shop
SELECT c.name
FROM customers AS c
WHERE NOT EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
ORDER BY c.name;

SELECT p.name
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
WHERE oi.product_id IS NULL
ORDER BY p.name;
```

> [!MISTAKE] NOT IN and NULL
> `WHERE id NOT IN (SELECT customer_id FROM …)` returns **no rows at all** if the subquery contains a single NULL, because `x NOT IN (…, NULL)` is unknown. `NOT EXISTS` doesn't have this trap.

```sql
CREATE TABLE a (x INTEGER);
CREATE TABLE b (x INTEGER);
INSERT INTO a VALUES (1), (2), (3);
INSERT INTO b VALUES (1), (NULL);
SELECT 'NOT IN' AS method, COUNT(*) AS rows FROM a WHERE x NOT IN (SELECT x FROM b)
UNION ALL
SELECT 'NOT EXISTS', COUNT(*) FROM a WHERE NOT EXISTS (SELECT 1 FROM b WHERE b.x = a.x);
```

## Set operations

`UNION`, `INTERSECT` and `EXCEPT` combine the results of two queries with the same columns:

- `UNION` — rows in either (duplicates removed; `UNION ALL` keeps them);
- `INTERSECT` — rows in both;
- `EXCEPT` — rows in the first but not the second.

```sql dataset=shop
-- Cities with customers who bought books, but none who bought electronics
SELECT c.city FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE p.category = 'Books'
EXCEPT
SELECT c.city FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE p.category = 'Electronics';
```

```quiz id=sql2-ex-q1 type=single skill=sql2-exists
? Which query finds products that appear in no order?
- `SELECT name FROM products WHERE id IN (SELECT product_id FROM order_items)`
+ `SELECT name FROM products AS p WHERE NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id)`
- `SELECT name FROM products JOIN order_items ON order_items.product_id = products.id`
- `SELECT name FROM products WHERE EXISTS (SELECT 1 FROM order_items)`
> NOT EXISTS with a correlated condition keeps exactly the products without matching order items.
```

```quiz id=sql2-ex-q2 type=truefalse skill=sql2-exists
? `UNION` keeps duplicate rows.
= false
> `UNION` removes duplicates; use `UNION ALL` to keep them (it's also faster).
```

```quiz id=sql2-ex-q3 type=single skill=sql2-exists
? Rows from query A that are not in query B:
- `A UNION B`
- `A INTERSECT B`
+ `A EXCEPT B`
- `A JOIN B`
> `EXCEPT` subtracts the second result from the first.
```

```exercise
sql2-ex-loyal-customers
```

> [!SUMMARY]
> - `EXISTS` / `NOT EXISTS` with a correlated subquery answer "is there any…?" questions.
> - Anti-joins find what's missing; prefer `NOT EXISTS` over `NOT IN` (NULL trap).
> - `UNION`, `INTERSECT`, `EXCEPT` combine result sets with the same columns.
