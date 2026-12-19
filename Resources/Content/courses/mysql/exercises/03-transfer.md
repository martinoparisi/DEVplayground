---
id: my-ex-transfer
title: Orders with foreign keys
kind: write
difficulty: intermediate
runtime: mysql
lesson: my-innodb
skills: my-innodb
ordered: true
---
## Description
Create two InnoDB tables:

- `customers(id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL)`;
- `orders(id INT AUTO_INCREMENT PRIMARY KEY, customer_id INT NOT NULL, total DECIMAL(8,2) NOT NULL)` with a foreign key to `customers(id)` that **cascades deletes**, and an index named `orders_customer` on `customer_id`.

Insert customers `Ada` and `Bob`, orders `(Ada, 30.00)`, `(Ada, 12.50)`, `(Bob, 8.00)`. Then, inside a transaction, delete Bob and commit. Finally return `name, orders, spent` for every remaining customer (`orders` = count, `spent` = sum of totals).

## Objective
Use foreign keys with ON DELETE CASCADE, indexes and transactions.

## Starter
```sql
CREATE TABLE customers (id INT, name VARCHAR(100));
CREATE TABLE orders (id INT, customer_id INT, total DECIMAL(8,2));
SELECT * FROM customers;
```

## Solution
```sql
CREATE TABLE customers (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL) ENGINE = InnoDB;
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    total DECIMAL(8,2) NOT NULL,
    INDEX orders_customer (customer_id),
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE = InnoDB;
INSERT INTO customers (name) VALUES ('Ada'), ('Bob');
INSERT INTO orders (customer_id, total) VALUES (1, 30.00), (1, 12.50), (2, 8.00);
START TRANSACTION;
DELETE FROM customers WHERE name = 'Bob';
COMMIT;
SELECT c.name, COUNT(o.id) AS orders, SUM(o.total) AS spent
FROM customers c LEFT JOIN orders o ON o.customer_id = c.id
GROUP BY c.id, c.name
ORDER BY c.name;
```

## Explanation
Deleting Bob cascades to his order, so only Ada's two orders remain. The transaction makes the delete atomic (with several statements it would matter even more).

## Hints
1. Declare `FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE` in `orders`.
2. Add `INDEX orders_customer (customer_id)`.
3. `START TRANSACTION; DELETE …; COMMIT;` then aggregate with a LEFT JOIN.

## Tests
```test name="Remaining customers"
```
```test name="Bob's order was cascaded"
@@query
SELECT COUNT(*) AS orders FROM orders;
```
```test name="Index and foreign key exist"
@@query
SELECT INDEX_NAME FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'orders' AND INDEX_NAME = 'orders_customer'
UNION ALL
SELECT DELETE_RULE FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'orders';
```
