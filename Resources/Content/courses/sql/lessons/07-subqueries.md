## Subqueries

A **subquery** is a query inside another query. In `WHERE`, it can produce a value or a list to compare against:

```sql dataset=shop
SELECT name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;
```

```sql dataset=shop
SELECT name
FROM customers
WHERE id IN (SELECT customer_id FROM orders WHERE status = 'pending');
```

`EXISTS` checks whether a correlated subquery returns any row — often clearer than a join for yes/no questions:

```sql dataset=shop
SELECT p.name
FROM products AS p
WHERE NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id);
```

## Common table expressions (WITH)

A **CTE** names an intermediate result, turning a nested query into readable steps:

```sql dataset=shop
WITH customer_spend AS (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS spent
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT c.name, ROUND(cs.spent, 2) AS spent
FROM customer_spend AS cs
JOIN customers AS c ON c.id = cs.customer_id
WHERE cs.spent > (SELECT AVG(spent) FROM customer_spend)
ORDER BY cs.spent DESC;
```

Read it top to bottom: first compute each customer's spend, then keep those above the average.

## Indexes

Finding rows by a condition normally requires scanning the whole table. An **index** is a sorted structure (a B-tree) on one or more columns that lets the database jump straight to matching rows — like the index at the back of a book.

```sql dataset=shop
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 1;
CREATE INDEX idx_orders_customer ON orders(customer_id);
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 1;
```

The plan changes from `SCAN orders` to `SEARCH orders USING INDEX`. Primary keys and `UNIQUE` columns are indexed automatically.

Indexes are not free: they use storage and every `INSERT`, `UPDATE` and `DELETE` must update them too. Add them for columns you frequently filter, join or sort on — foreign keys are typical candidates — not for every column.

```quiz id=sql-sub-q1 type=single skill=sql-advanced
? Which query finds products more expensive than the average?
+ `SELECT name FROM products WHERE price > (SELECT AVG(price) FROM products);`
- `SELECT name FROM products WHERE price > AVG(price);`
- `SELECT name FROM products HAVING price > AVG(price);`
> An aggregate over the whole table needs its own (sub)query when used in a row filter.
```

```quiz id=sql-sub-q2 type=multiple skill=sql-advanced
? What are costs of adding an index? Select all that apply.
+ Extra storage
+ Slower inserts and updates
- Slower lookups on the indexed column
> Lookups get faster; writes pay the maintenance cost.
```

```quiz id=sql-sub-q3 type=truefalse skill=sql-advanced
? A CTE (`WITH name AS (...)`) can be referenced more than once in the main query.
= true
> That is one of its advantages over repeating a subquery.
```

```exercise
sql-ex-above-average
```

> [!SUMMARY]
> - Subqueries return values or lists for `WHERE`; `EXISTS` tests for related rows.
> - `WITH` names intermediate results and makes complex queries readable.
> - Indexes speed up searches, joins and sorting on their columns at the cost of storage and slower writes.
