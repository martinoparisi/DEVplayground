## Several CTEs in a row

A `WITH` clause can define several named results, each one able to use the previous ones. Complex questions become a sequence of small, testable steps:

```sql dataset=shop
WITH order_totals AS (
    SELECT o.id, o.customer_id, SUM(oi.quantity * oi.unit_price) AS total
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status = 'delivered'
    GROUP BY o.id
),
customer_totals AS (
    SELECT customer_id, COUNT(*) AS orders, SUM(total) AS spent
    FROM order_totals
    GROUP BY customer_id
)
SELECT c.name, ct.orders, ROUND(ct.spent, 2) AS spent
FROM customer_totals AS ct
JOIN customers AS c ON c.id = ct.customer_id
ORDER BY ct.spent DESC;
```

## WITH RECURSIVE

A **recursive CTE** refers to itself. It has two parts joined by `UNION ALL`: an **anchor** that produces the first rows, and a **recursive** part that produces new rows from the previous ones, until it returns nothing:

```sql
WITH RECURSIVE counter(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM counter WHERE n < 5
)
SELECT n, n * n AS square FROM counter;
```

The `WHERE n < 5` condition is essential: without it the recursion never ends.

```quiz id=sql2-rec-q1 type=single skill=sql2-cte
? In a recursive CTE, what stops the recursion?
- The `UNION ALL` keyword
- A `LIMIT` on the anchor
+ The recursive part returning no new rows (usually because of a `WHERE` condition)
- The end of the table
> Each step feeds the rows produced by the previous step; when a step produces nothing, the CTE is complete.
```

## A calendar to fill the gaps

Reports grouped by month silently skip months with no data. Generate every month with a recursive CTE, then `LEFT JOIN` the data to it:

```sql dataset=shop
WITH RECURSIVE months(month) AS (
    SELECT '2025-03-01'
    UNION ALL
    SELECT date(month, '+1 month') FROM months WHERE month < '2025-10-01'
),
sales AS (
    SELECT strftime('%Y-%m', o.ordered_on) AS ym, COUNT(DISTINCT o.id) AS orders
    FROM orders AS o
    WHERE o.status = 'delivered'
    GROUP BY ym
)
SELECT strftime('%Y-%m', m.month) AS month, COALESCE(s.orders, 0) AS delivered_orders
FROM months AS m
LEFT JOIN sales AS s ON s.ym = strftime('%Y-%m', m.month)
ORDER BY month;
```

Months without deliveries now appear with 0 instead of disappearing.

## Walking a hierarchy

Recursion also walks trees stored as parent references — categories, folders, managers:

```sql
CREATE TABLE staff (id INTEGER PRIMARY KEY, name TEXT, manager_id INTEGER REFERENCES staff(id));
INSERT INTO staff VALUES (1, 'Ada', NULL), (2, 'Grace', 1), (3, 'Linus', 1), (4, 'Guido', 2), (5, 'Barbara', 4);

WITH RECURSIVE chain(id, name, depth) AS (
    SELECT id, name, 0 FROM staff WHERE manager_id IS NULL
    UNION ALL
    SELECT s.id, s.name, c.depth + 1
    FROM staff AS s
    JOIN chain AS c ON s.manager_id = c.id
)
SELECT substr('........', 1, depth * 2) || name AS org_chart, depth
FROM chain
ORDER BY id;
```

```quiz id=sql2-rec-q2 type=truefalse skill=sql2-cte
? A later CTE in the same `WITH` clause can use the CTEs defined before it.
= true
> CTEs are defined in order; each can reference the previous ones, which is what makes step-by-step queries possible.
```

```quiz id=sql2-rec-q3 type=fill skill=sql2-cte
? Complete: the anchor and the recursive part of a recursive CTE are combined with `UNION ___`.
= ALL
> `UNION ALL` appends the new rows of each step. (Plain `UNION` also works but removes duplicates at extra cost.)
```

```exercise
sql2-ex-calendar
```

> [!SUMMARY]
> - Chain CTEs to build a query in readable steps.
> - `WITH RECURSIVE`: anchor `UNION ALL` recursive step, with a stop condition.
> - Generate calendars or sequences, then `LEFT JOIN` data to fill gaps with `COALESCE(…, 0)`.
> - Recursive joins walk hierarchies of parent references.
