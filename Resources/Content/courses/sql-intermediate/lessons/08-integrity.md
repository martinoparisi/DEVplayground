## Let the database enforce the rules

Application code has bugs; constraints don't forget. Rules declared in the schema are checked on **every** write, from every program:

```sql
CREATE TABLE accounts (
    id      INTEGER PRIMARY KEY,
    email   TEXT NOT NULL UNIQUE,
    balance INTEGER NOT NULL DEFAULT 0 CHECK (balance >= 0)
);
INSERT INTO accounts (email, balance) VALUES ('ada@example.com', 100);
INSERT OR IGNORE INTO accounts (email) VALUES ('ada@example.com');
UPDATE OR IGNORE accounts SET balance = balance - 500 WHERE id = 1;
SELECT * FROM accounts;
```

The duplicate email and the negative balance were both rejected (`OR IGNORE` skips the offending statement instead of failing). In normal code you'd let the error surface and show it to the user.

## Foreign keys and cascades

A foreign key guarantees that a reference points to an existing row. `ON DELETE` says what happens to the children when the parent goes away:

- `RESTRICT` (or the default) — refuse to delete a parent that still has children;
- `CASCADE` — delete the children too;
- `SET NULL` — keep the children but clear the reference.

```sql
PRAGMA foreign_keys = ON;
CREATE TABLE posts (id INTEGER PRIMARY KEY, title TEXT NOT NULL);
CREATE TABLE comments (
    id      INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    body    TEXT NOT NULL
);
INSERT INTO posts VALUES (1, 'Hello'), (2, 'Window functions');
INSERT INTO comments (post_id, body) VALUES (1, 'First!'), (2, 'Great post'), (2, 'Thanks');
DELETE FROM posts WHERE id = 2;
SELECT post_id, body FROM comments;
```

> [!NOTE] SQLite specifics
> SQLite checks foreign keys only after `PRAGMA foreign_keys = ON` (Dev Playground turns it on for you). PostgreSQL and MySQL always enforce them.

## Triggers

A **trigger** runs SQL automatically before or after an `INSERT`, `UPDATE` or `DELETE`. Inside it, `OLD` is the row before the change and `NEW` the row after. A typical use is an audit log:

```sql dataset=shop
CREATE TABLE price_history (
    product_id INTEGER,
    old_price  REAL,
    new_price  REAL
);

CREATE TRIGGER log_price_change
AFTER UPDATE OF price ON products
WHEN OLD.price <> NEW.price
BEGIN
    INSERT INTO price_history VALUES (NEW.id, OLD.price, NEW.price);
END;

UPDATE products SET price = 79.90 WHERE id = 1;
UPDATE products SET price = price WHERE id = 2;
UPDATE products SET price = 12.99 WHERE id = 8;
SELECT p.name, h.old_price, h.new_price
FROM price_history AS h
JOIN products AS p ON p.id = h.product_id;
```

The second update didn't change the price, so the `WHEN` condition skipped it.

> [!TIP] Use triggers sparingly
> Triggers are invisible from the code that runs the statement. Keep them for cross-cutting rules like auditing or denormalised counters, and document them.

```quiz id=sql2-int-q1 type=single skill=sql2-integrity
? Deleting a customer should also delete their orders. Which foreign key option on `orders.customer_id`?
- `ON DELETE SET NULL`
+ `ON DELETE CASCADE`
- `ON DELETE RESTRICT`
- `ON UPDATE CASCADE`
> CASCADE deletes the child rows together with the parent.
```

```quiz id=sql2-int-q2 type=truefalse skill=sql2-integrity
? A CHECK constraint is verified only when a row is inserted, not when it is updated.
= false
> Constraints are checked on every insert **and** update.
```

```quiz id=sql2-int-q3 type=fill skill=sql2-integrity
? Inside an `AFTER UPDATE` trigger, the row's values after the change are available as `___.column`.
= NEW
> `NEW` holds the updated values, `OLD` the previous ones.
```

```exercise
sql2-ex-audit
```

> [!SUMMARY]
> - `NOT NULL`, `UNIQUE`, `CHECK` and foreign keys are enforced on every write.
> - `ON DELETE CASCADE / SET NULL / RESTRICT` decide what happens to children.
> - Triggers run SQL automatically; `OLD` and `NEW` give the row before and after.
