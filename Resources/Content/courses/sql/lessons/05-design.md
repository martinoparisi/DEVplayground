## Creating tables

`CREATE TABLE` defines columns, their types and the rules the data must follow:

```sql
CREATE TABLE authors (
    id    INTEGER PRIMARY KEY,
    name  TEXT NOT NULL,
    email TEXT UNIQUE
);

CREATE TABLE books (
    id        INTEGER PRIMARY KEY,
    title     TEXT NOT NULL,
    year      INTEGER CHECK (year > 1400),
    author_id INTEGER NOT NULL REFERENCES authors(id)
);

INSERT INTO authors (name, email) VALUES ('Ursula K. Le Guin', 'ursula@example.com');
INSERT INTO books (title, year, author_id) VALUES ('A Wizard of Earthsea', 1968, 1);
SELECT b.title, a.name FROM books AS b JOIN authors AS a ON a.id = b.author_id;
```

## Types

SQLite has a small set of storage classes — `INTEGER`, `REAL`, `TEXT`, `BLOB` and `NULL` — and is flexible about types. PostgreSQL and MySQL are stricter and offer many more (`VARCHAR(n)`, `NUMERIC(10,2)`, `DATE`, `TIMESTAMP`, `BOOLEAN`, `JSONB`…). The ideas in this lesson apply to all of them.

> [!TIP] Money
> Avoid floating point for money in real systems: store integer cents (`INTEGER`) or use an exact decimal type (`NUMERIC(10,2)` in PostgreSQL).

## Constraints

Constraints make the database **reject invalid data**, no matter which program writes it:

| Constraint | Guarantees |
|------------|-----------|
| `PRIMARY KEY` | Unique, non-null identifier for each row |
| `NOT NULL` | A value is always present |
| `UNIQUE` | No two rows share the value |
| `CHECK (condition)` | Every row satisfies the condition |
| `REFERENCES table(col)` | A **foreign key**: the value exists in the other table |
| `DEFAULT value` | Value used when none is given |

Watch a constraint at work:

```sql error
CREATE TABLE accounts (id INTEGER PRIMARY KEY, balance INTEGER NOT NULL CHECK (balance >= 0));
INSERT INTO accounts (balance) VALUES (100);
INSERT INTO accounts (balance) VALUES (-5);
```

The second insert fails with `CHECK constraint failed` — an application bug cannot create a negative balance.

## Normalisation in one idea

Store each fact **once**. If customer data were repeated in every order, changing an email would require updating many rows — and missing one creates contradictory data. Splitting data into tables connected by keys (customers ↔ orders ↔ order_items ↔ products) avoids this. That is the core of **normalisation**.

A **many-to-many** relationship (an order has many products; a product appears in many orders) needs a **junction table** — `order_items` — with a foreign key to each side and its own columns (quantity, price at the time of purchase).

```quiz id=sql-design-q1 type=single skill=sql-design
? Where should the price paid be stored, so that changing a product's price later doesn't change old orders?
- Only in `products.price`
+ In `order_items.unit_price`, copied at purchase time
- In `customers`
> Historical facts belong to the event (the order line), not the current catalogue.
```

```quiz id=sql-design-q2 type=multiple skill=sql-design
? Which constraints would reject inserting a book with `author_id = 999` when no such author exists, or without a title? Select all that apply.
+ `REFERENCES authors(id)` on `author_id`
+ `NOT NULL` on `title`
- `UNIQUE` on `title`
> The foreign key checks existence; NOT NULL requires a title.
```

```quiz id=sql-design-q3 type=truefalse skill=sql-design
? Constraints are only useful if every application remembers to check the same rules.
= false
> Constraints are enforced by the database itself, for every program that writes to it.
```

> [!NOTE] Foreign keys in SQLite
> SQLite enforces foreign keys only when `PRAGMA foreign_keys = ON` — Dev Playground turns it on for every database.

```exercise
sql-ex-create-table
```

> [!SUMMARY]
> - `CREATE TABLE` defines columns, types and constraints.
> - Constraints (PRIMARY KEY, NOT NULL, UNIQUE, CHECK, REFERENCES) make bad data impossible.
> - Store each fact once; connect tables with keys; many-to-many needs a junction table.
