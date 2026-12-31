## INSERT

```sql dataset=shop
INSERT INTO products (name, category, price, stock)
VALUES ('Mouse pad', 'Electronics', 12.00, 80),
       ('Pencil set', 'Stationery', 7.50, 40);

SELECT id, name, price FROM products ORDER BY id DESC LIMIT 2;
```

List the columns explicitly: the statement keeps working if columns are added later, and omitted columns get their `DEFAULT` (or NULL). An `INTEGER PRIMARY KEY` is assigned automatically.

## UPDATE

`UPDATE` changes existing rows — **all rows matched by WHERE**:

```sql dataset=shop
UPDATE products
SET price = ROUND(price * 0.9, 2)
WHERE category = 'Books';

SELECT name, price FROM products WHERE category = 'Books';
```

> [!WARNING] UPDATE and DELETE without WHERE
> `UPDATE products SET price = 0;` changes **every** product. `DELETE FROM orders;` empties the table. Before running a modification, run the same `WHERE` in a `SELECT` to see which rows will be affected.

## DELETE

```sql dataset=shop
DELETE FROM order_items WHERE order_id = 6;
DELETE FROM orders WHERE id = 6;
SELECT COUNT(*) AS orders_left FROM orders;
```

Order matters: order 6 has order lines referencing it, so the lines are deleted first. Deleting the order first would violate the foreign key from `order_items.order_id`.

## Transactions

A **transaction** groups statements so they succeed or fail **together**. If anything goes wrong before `COMMIT`, `ROLLBACK` undoes all of it — essential for operations like transferring stock or money:

```sql dataset=shop
BEGIN;
UPDATE products SET stock = stock - 1 WHERE id = 3;
INSERT INTO orders (customer_id, ordered_on, status) VALUES (2, '2025-11-01', 'pending');
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (last_insert_rowid(), 3, 1, 249.00);
COMMIT;

SELECT stock FROM products WHERE id = 3;
```

Databases guarantee the **ACID** properties for transactions: Atomic (all or nothing), Consistent (constraints hold), Isolated (concurrent transactions don't see each other's half-done work) and Durable (committed data survives crashes).

```quiz id=sql-mod-q1 type=single skill=sql-modify
? What does `DELETE FROM customers;` do?
- Deletes the table structure
+ Deletes every row but keeps the table
- Nothing without a WHERE
> DELETE removes rows; `DROP TABLE` removes the table itself.
```

```quiz id=sql-mod-q2 type=single skill=sql-modify
? Halfway through a transaction an INSERT fails a constraint. What should happen?
+ ROLLBACK, so none of the transaction's changes remain
- COMMIT the statements that worked
- Nothing, the database will fix it
> Atomicity: either the whole group of changes happens or none of it.
```

```quiz id=sql-mod-q3 type=multiple skill=sql-modify
? Safe habits before running an UPDATE in production? Select all that apply.
+ Run the WHERE condition in a SELECT first
+ Wrap related changes in a transaction
- Remove the WHERE clause to be sure everything is updated
+ Have a backup
> Check scope, group changes, and keep a way back.
```

```exercise
sql-ex-update
```

> [!SUMMARY]
> - `INSERT INTO t (cols) VALUES (…)`; list columns explicitly.
> - `UPDATE … SET … WHERE …` and `DELETE FROM … WHERE …` affect every matched row — check the WHERE first.
> - Transactions (`BEGIN` … `COMMIT`/`ROLLBACK`) make groups of changes atomic.
