---
id: pg-ex-schema
title: A well-typed table
kind: write
difficulty: beginner
runtime: postgres
lesson: pg-types
skills: pg-types
ordered: true
---
## Description
Create a table `products` with:

| Column | Type and rules |
|--------|----------------|
| `id` | `bigint` identity primary key |
| `name` | `text`, required, unique |
| `price` | `numeric(8,2)`, required, must be ≥ 0 |
| `in_stock` | `boolean`, required, default `true` |
| `added_at` | `timestamptz`, required, default `now()` |

Insert `Keyboard` at 89.90 and `Cable` at 4.50 (the second one not in stock), then select `name, price, in_stock` ordered by `price`.

## Objective
Choose PostgreSQL types and constraints.

## Starter
```sql
CREATE TABLE products (
    id int,
    name text,
    price real
);
INSERT INTO products (id, name, price) VALUES (1, 'Keyboard', 89.90), (2, 'Cable', 4.50);
SELECT name, price FROM products ORDER BY price;
```

## Solution
```sql
CREATE TABLE products (
    id       bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name     text NOT NULL UNIQUE,
    price    numeric(8,2) NOT NULL CHECK (price >= 0),
    in_stock boolean NOT NULL DEFAULT true,
    added_at timestamptz NOT NULL DEFAULT now()
);
INSERT INTO products (name, price) VALUES ('Keyboard', 89.90);
INSERT INTO products (name, price, in_stock) VALUES ('Cable', 4.50, false);
SELECT name, price, in_stock FROM products ORDER BY price;
```

## Explanation
Identity generates the ids; `numeric(8,2)` stores exact prices; defaults fill `in_stock` and `added_at`; the CHECK and UNIQUE constraints make invalid data impossible.

## Hints
1. `id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY` — don't insert ids yourself.
2. `price numeric(8,2) NOT NULL CHECK (price >= 0)`.
3. Use `DEFAULT true` and `DEFAULT now()`.

## Tests
```test name="Final query"
```
```test name="Column types"
@@query
SELECT column_name, data_type, is_nullable, column_default IS NOT NULL OR is_identity = 'YES' AS has_default
FROM information_schema.columns WHERE table_name = 'products' ORDER BY ordinal_position;
```
```test name="Constraints"
@@query
SELECT contype, count(*) FROM pg_constraint WHERE conrelid = 'products'::regclass GROUP BY contype ORDER BY contype;
```
