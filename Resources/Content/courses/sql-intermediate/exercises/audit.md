---
id: sql2-ex-audit
title: A stock audit trigger
kind: write
difficulty: advanced
runtime: sqlite
dataset: shop
lesson: sql2-integrity
skills: sql2-integrity
ordered: true
---
## Description
Create a table `stock_log (product_id INTEGER, change INTEGER, reason TEXT)` and a trigger that, **after every update of `stock` on `products` that actually changes it**, logs one row: the product id, the difference `new − old`, and the reason `'restock'` when stock went up or `'sale'` when it went down. Updates that change other columns, or set the same stock, must not be logged.

The checks run their own updates after your script, then read `stock_log`.

## Objective
Keep an automatic audit trail with a trigger.

## Starter
```sql
CREATE TABLE stock_log (product_id INTEGER, change INTEGER, reason TEXT);
-- CREATE TRIGGER ...
```

## Solution
```sql
CREATE TABLE stock_log (product_id INTEGER, change INTEGER, reason TEXT);

CREATE TRIGGER log_stock_change
AFTER UPDATE OF stock ON products
WHEN NEW.stock <> OLD.stock
BEGIN
    INSERT INTO stock_log (product_id, change, reason)
    VALUES (NEW.id, NEW.stock - OLD.stock,
            CASE WHEN NEW.stock > OLD.stock THEN 'restock' ELSE 'sale' END);
END;
```

## Explanation
`AFTER UPDATE OF stock` fires only for updates that set the `stock` column, and the `WHEN` clause skips those that leave it unchanged. Inside the trigger, `OLD` and `NEW` give the row before and after, so the change and its direction come straight from them — no application code needs to remember to write the log.

## Hints
1. `CREATE TRIGGER name AFTER UPDATE OF stock ON products WHEN NEW.stock <> OLD.stock BEGIN … END;`
2. Inside: `INSERT INTO stock_log VALUES (NEW.id, NEW.stock - OLD.stock, CASE … END);`
3. `CASE WHEN NEW.stock > OLD.stock THEN 'restock' ELSE 'sale' END`.

## Tests
```test name="Changes are logged"
@@query
UPDATE products SET stock = stock - 5 WHERE id = 1;
UPDATE products SET stock = stock + 20 WHERE id IN (3, 10);
UPDATE products SET price = 99 WHERE id = 2;
UPDATE products SET stock = stock WHERE id = 4;
SELECT product_id, change, reason FROM stock_log ORDER BY rowid;
```
```test name="Only stock changes count"
@@query
UPDATE products SET stock = 0 WHERE category = 'Home';
UPDATE products SET name = upper(name);
SELECT reason, COUNT(*) AS entries, SUM(change) AS total FROM stock_log GROUP BY reason ORDER BY reason;
```
