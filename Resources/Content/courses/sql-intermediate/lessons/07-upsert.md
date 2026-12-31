## Views: saved queries

A **view** gives a name to a query. You then select from it like a table, and it always reflects the current data — nothing is copied:

```sql dataset=shop
CREATE VIEW order_totals AS
SELECT o.id, o.customer_id, o.status, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.id;

SELECT status, COUNT(*) AS orders, ROUND(SUM(total), 2) AS revenue
FROM order_totals
GROUP BY status
ORDER BY revenue DESC;

UPDATE order_items SET quantity = 3 WHERE order_id = 12;
SELECT id, total FROM order_totals WHERE id = 12;
```

Views keep complex logic in one place: every report that needs order totals uses the same definition.

## Upsert: insert or update

Importing data often means "insert this row, or update it if it already exists". `INSERT … ON CONFLICT … DO UPDATE` (an **upsert**) does it in one statement. Inside `DO UPDATE`, `excluded` refers to the row you tried to insert:

```sql dataset=shop
INSERT INTO products (id, name, category, price, stock) VALUES
    (11, 'Coffee mug', 'Home', 9.90, 30),
    (15, 'Cable organiser', 'Home', 12.00, 40)
ON CONFLICT (id) DO UPDATE SET stock = stock + excluded.stock;

SELECT id, name, stock FROM products WHERE id IN (11, 15);
```

Product 11 existed, so its stock grew by 30; product 15 was new, so it was inserted. `ON CONFLICT DO NOTHING` simply skips rows that would collide.

## RETURNING

`RETURNING` makes `INSERT`, `UPDATE` and `DELETE` hand back the affected rows — no second query needed to learn generated ids or new values:

```sql dataset=shop
UPDATE products
SET price = ROUND(price * 0.9, 2)
WHERE category = 'Books'
RETURNING id, name, price AS discounted_price;
```

```sql dataset=shop
DELETE FROM orders
WHERE status = 'cancelled'
  AND NOT EXISTS (SELECT 1 FROM order_items WHERE order_id = orders.id)
RETURNING id;

INSERT INTO customers (name, email, city, joined_on)
VALUES ('Hedy Lamarr', 'hedy@example.com', 'Vienna', '2025-11-02')
RETURNING id, name;
```

The cancelled order still has items, so nothing is deleted (an empty result), while the new customer gets id 11.

```quiz id=sql2-ups-q1 type=single skill=sql2-modify
? In `ON CONFLICT (sku) DO UPDATE SET qty = qty + excluded.qty`, what is `excluded.qty`?
- The quantity stored before the statement
+ The quantity in the row you tried to insert
- The quantity of the row that was deleted
- Always NULL
> `excluded` is the proposed row; the bare column name refers to the existing row.
```

```quiz id=sql2-ups-q2 type=truefalse skill=sql2-modify
? A view stores a copy of the rows at the moment it is created.
= false
> A view stores only the query. Every SELECT runs it again on the current data.
```

```quiz id=sql2-ups-q3 type=fill skill=sql2-modify
? Complete to get back the ids of deleted rows: `DELETE FROM sessions WHERE expired = 1 ___ id;`
= RETURNING
> `RETURNING` lists the columns of every affected row.
```

```exercise
sql2-ex-restock
```

> [!SUMMARY]
> - `CREATE VIEW name AS SELECT …` saves a query; it always shows current data.
> - `INSERT … ON CONFLICT (key) DO UPDATE SET col = … excluded.col …` inserts or updates.
> - `RETURNING` returns the rows changed by `INSERT`, `UPDATE` or `DELETE`.
