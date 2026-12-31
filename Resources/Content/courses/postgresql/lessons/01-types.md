## The developer's favourite database

PostgreSQL is a free, open-source relational database known for correctness, standards compliance and extensibility. Everything from the SQL course applies; PostgreSQL adds a richer type system and powerful features you'll meet in this course.

> [!NOTE] Running PostgreSQL here
> Examples run on a real PostgreSQL 16 server in a Docker container. Enable Docker and download the image once in **Settings › Runtimes**; each run gets a fresh, empty database that is deleted afterwards. The SQL playground can also switch its engine to PostgreSQL for persistent experiments.

## Choosing types

| Need | Type | Notes |
|------|------|-------|
| whole numbers | `integer`, `bigint` | `bigint` for ids and counters that may grow |
| money, exact decimals | `numeric(10,2)` | never `real`/`double` for money |
| text | `text` | no performance difference from `varchar(n)`; add a CHECK if you need a limit |
| true/false | `boolean` | |
| dates and times | `date`, `timestamptz` | `timestamptz` stores an absolute instant — use it for events |
| identifiers from outside | `uuid` | `gen_random_uuid()` generates one |

```postgresql
CREATE TABLE events (
    id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title      text NOT NULL CHECK (length(title) BETWEEN 3 AND 100),
    price      numeric(8,2) NOT NULL DEFAULT 0 CHECK (price >= 0),
    starts_at  timestamptz NOT NULL,
    published  boolean NOT NULL DEFAULT false
);

INSERT INTO events (title, price, starts_at) VALUES
    ('Intro to SQL', 0, '2026-12-01 18:00+01'),
    ('Advanced Postgres', 49.90, '2026-12-08 18:00+01');

SELECT id, title, price, starts_at::date AS day, published FROM events ORDER BY starts_at;
```

- `GENERATED ALWAYS AS IDENTITY` is the SQL-standard auto-increment (older code uses `serial`).
- `::date` is PostgreSQL's cast operator (standard SQL: `CAST(x AS date)`).
- CHECK constraints reject invalid rows at the database level — the last line of defence for data quality.

## Constraints at work

```postgresql error
CREATE TABLE accounts (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email text NOT NULL UNIQUE,
    balance numeric(12,2) NOT NULL CHECK (balance >= 0)
);
INSERT INTO accounts (email, balance) VALUES ('ada@example.com', 100);
INSERT INTO accounts (email, balance) VALUES ('ada@example.com', 50);
```

The second insert fails with a **unique violation**: the database guarantees what application code might forget.

## Useful functions

```postgresql dataset=shop
SELECT name,
       upper(left(name, 3))                     AS code,
       price,
       round(price * 1.22, 2)                   AS with_vat,
       ordered.last_order
FROM products
LEFT JOIN LATERAL (
    SELECT max(o.ordered_on) AS last_order
    FROM order_items oi JOIN orders o ON o.id = oi.order_id
    WHERE oi.product_id = products.id
) AS ordered ON true
WHERE category = 'Books'
ORDER BY price DESC;
```

(`LATERAL` lets a subquery refer to columns of the row being processed — handy for "latest X per row".)

```quiz id=pg-types-q1 type=single skill=pg-types
? Which type should store product prices?
+ `numeric(10,2)`
- `real`
- `double precision`
- `text`
> Floating-point types can't represent most decimal fractions exactly.
```

```quiz id=pg-types-q2 type=truefalse skill=pg-types
? A CHECK constraint is enforced by the database for every INSERT and UPDATE, regardless of which application writes the data.
= true
> Constraints protect the data even when application code has bugs.
```

```exercise
pg-ex-schema
```

> [!SUMMARY]
> - Pick precise types: `numeric` for money, `timestamptz` for events, `bigint` identity keys.
> - Constraints (NOT NULL, UNIQUE, CHECK, foreign keys) keep data valid.
> - `::type` casts; `LATERAL` joins can compute per-row subqueries.
