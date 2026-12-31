## InnoDB: transactions and foreign keys

MySQL supports several storage engines; **InnoDB** (the default) provides transactions, row-level locking, crash recovery and foreign keys. Use it for everything unless you have a very specific reason not to.

```mysql
CREATE TABLE authors (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL);
CREATE TABLE books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    author_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    FOREIGN KEY (author_id) REFERENCES authors(id) ON DELETE CASCADE
);
INSERT INTO authors (name) VALUES ('Austen'), ('Herbert');
INSERT INTO books (author_id, title) VALUES (1, 'Emma'), (1, 'Persuasion'), (2, 'Dune');

START TRANSACTION;
DELETE FROM authors WHERE name = 'Austen';      -- cascades to her books
SELECT COUNT(*) AS books_left FROM books;
ROLLBACK;                                       -- changed our mind: everything is back

SELECT a.name, COUNT(b.id) AS books FROM authors a LEFT JOIN books b ON b.author_id = a.id GROUP BY a.id, a.name ORDER BY a.name;
```

`ON DELETE CASCADE` deletes child rows automatically; the default (`RESTRICT`) refuses to delete a parent that still has children.

## Indexes and EXPLAIN

MySQL indexes primary keys, unique columns and foreign keys automatically. Add others for the columns your queries filter, join and sort on:

```mysql
CREATE TABLE events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    kind VARCHAR(20) NOT NULL,
    created_at DATETIME NOT NULL,
    INDEX events_user_time (user_id, created_at)
);
INSERT INTO events (user_id, kind, created_at) VALUES (1, 'login', '2026-01-01 09:00'), (2, 'login', '2026-01-01 10:00'), (1, 'logout', '2026-01-01 11:00');
EXPLAIN SELECT kind FROM events WHERE user_id = 1 ORDER BY created_at;
```

In the `EXPLAIN` output, `key` shows the chosen index and `type` how rows are found (`ref`/`range` good, `ALL` = full table scan). A composite index `(user_id, created_at)` serves "filter by user, order by time" in one structure — column order matters.

## Users and privileges

Applications should connect with a dedicated account that has only the privileges it needs:

```mysql norun
CREATE USER 'shop_app'@'%' IDENTIFIED BY 'a-long-random-password';
GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO 'shop_app'@'%';
-- no DROP, no GRANT, no access to other databases
```

(Here, your code itself runs as such a limited user: it can only use its own temporary database.) Backups are made with `mysqldump shop > shop.sql` or physical backup tools, and restored by replaying the SQL.

```quiz id=my-innodb-q1 type=single skill=my-innodb
? A parent row with children is deleted, and the foreign key has no ON DELETE clause. What happens?
+ The delete fails because the default is RESTRICT
- The children are deleted too
- The children's foreign key becomes NULL
- The delete succeeds and leaves orphans
> Without CASCADE or SET NULL, InnoDB protects referential integrity by refusing the delete.
```

```quiz id=my-innodb-q2 type=single skill=my-innodb
? In EXPLAIN output, `type: ALL` on a big table usually means…
+ A full table scan: consider an index for the WHERE/JOIN columns
- The query uses every index
- The result contains all rows
- The query was cached
> ALL reads every row; ref/range/const use indexes.
```

```exercise
my-ex-transfer
```

> [!SUMMARY]
> - InnoDB gives transactions (`START TRANSACTION`/`COMMIT`/`ROLLBACK`) and foreign keys with cascade options.
> - Composite indexes serve combined filters and sorts; read `EXPLAIN` (`key`, `type`).
> - Applications use least-privilege accounts.
