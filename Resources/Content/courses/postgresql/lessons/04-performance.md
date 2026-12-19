## Indexes

Without an index, finding rows means reading the whole table (a **sequential scan**). An index is a sorted structure that lets PostgreSQL jump to matching rows. The default **B-tree** index supports `=`, `<`, `>`, `BETWEEN`, `ORDER BY` and prefix `LIKE 'abc%'`; **GIN** indexes support JSONB containment, arrays and full-text search.

```postgresql norun
CREATE INDEX orders_customer_idx ON orders (customer_id);                 -- foreign keys are not indexed automatically
CREATE INDEX orders_status_date_idx ON orders (status, ordered_on DESC);   -- multi-column: order matters
CREATE INDEX gadgets_specs_idx ON gadgets USING gin (specs);               -- for @> queries
CREATE UNIQUE INDEX users_email_idx ON users (lower(email));               -- expression index: case-insensitive uniqueness
```

Indexes speed up reads but slow down writes and take space: add them for real query patterns, not "just in case".

## EXPLAIN

`EXPLAIN` shows the plan PostgreSQL chose; `EXPLAIN ANALYZE` runs the query and adds real timings and row counts:

```text norun
EXPLAIN ANALYZE SELECT * FROM orders WHERE customer_id = 42;

Index Scan using orders_customer_idx on orders  (cost=0.29..8.31 rows=1 width=40) (actual time=0.021..0.023 rows=3 loops=1)
  Index Cond: (customer_id = 42)
Planning Time: 0.110 ms
Execution Time: 0.045 ms
```

Look for `Seq Scan` on large tables combined with a selective `WHERE`, and for estimated `rows` far from the actual ones (run `ANALYZE` to refresh statistics). Tiny tables like the sample dataset are always scanned sequentially — that's the fastest plan for them.

## Transactions

A transaction groups statements so they succeed or fail together. Everything between `BEGIN` and `COMMIT` is invisible to other sessions until committed, and `ROLLBACK` undoes it:

```postgresql
CREATE TABLE wallets (owner text PRIMARY KEY, balance numeric(10,2) NOT NULL CHECK (balance >= 0));
INSERT INTO wallets VALUES ('ada', 100), ('bob', 20);

BEGIN;
UPDATE wallets SET balance = balance - 30 WHERE owner = 'ada';
UPDATE wallets SET balance = balance + 30 WHERE owner = 'bob';
COMMIT;

BEGIN;
UPDATE wallets SET balance = 0 WHERE owner = 'ada';             -- a change we decide not to keep
ROLLBACK;                                                      -- undone: ada still has 70

SELECT * FROM wallets ORDER BY owner;
```

If a statement inside a transaction **fails** — say a transfer that would make a balance negative and violate the CHECK — PostgreSQL aborts the transaction: every further statement is rejected until `ROLLBACK`, and none of its changes are kept. Here, scripts stop at the first error, so try the failing case yourself in the SQL playground with the PostgreSQL engine.

## Upserts

`INSERT … ON CONFLICT` inserts a row, or updates the existing one when a unique constraint would be violated — atomically, without race conditions:

```postgresql
CREATE TABLE stock (sku text PRIMARY KEY, quantity int NOT NULL);
INSERT INTO stock VALUES ('mug', 5);

INSERT INTO stock (sku, quantity) VALUES ('mug', 3), ('pen', 10)
ON CONFLICT (sku) DO UPDATE SET quantity = stock.quantity + EXCLUDED.quantity;

SELECT * FROM stock ORDER BY sku;
```

`EXCLUDED` refers to the row you tried to insert. `ON CONFLICT DO NOTHING` simply skips duplicates.

```quiz id=pg-perf-q1 type=single skill=pg-performance
? Queries filter on `orders.customer_id`, a foreign key column. What should you add?
+ An index on `orders (customer_id)`
- Nothing: foreign keys are indexed automatically
- A GIN index on the whole table
- A CHECK constraint
> PostgreSQL indexes primary keys and unique constraints, but not the referencing side of foreign keys.
```

```quiz id=pg-perf-q2 type=single skill=pg-performance
? After these statements, what does `SELECT hits FROM visits WHERE page = 'home'` return?
~~~
CREATE TABLE visits (page text PRIMARY KEY, hits int NOT NULL);
INSERT INTO visits VALUES ('home', 1) ON CONFLICT (page) DO UPDATE SET hits = visits.hits + 1;
INSERT INTO visits VALUES ('home', 1) ON CONFLICT (page) DO UPDATE SET hits = visits.hits + 1;
INSERT INTO visits VALUES ('home', 1) ON CONFLICT (page) DO NOTHING;
~~~
+ 2
- 1
- 3
- An error: duplicate key
> The first insert creates the row, the second conflicts and increments it, the third is skipped.
```

```exercise
pg-ex-upsert
```

> [!SUMMARY]
> - B-tree indexes for equality/range/sort, GIN for JSONB and arrays; index foreign keys you filter on.
> - `EXPLAIN ANALYZE` shows the real plan and timings.
> - Transactions make multi-step changes atomic; `ON CONFLICT` implements safe upserts.
