---
id: sql-ex-create-table
title: Design a reviews table
kind: write
difficulty: intermediate
runtime: sqlite
dataset: shop
lesson: sql-design
skills: sql-design
---
## Description
Create a table `reviews` with exactly these columns, in this order:

| Column | Type | Rules |
|--------|------|-------|
| `id` | `INTEGER` | primary key |
| `product_id` | `INTEGER` | required, references `products(id)` |
| `customer_id` | `INTEGER` | required, references `customers(id)` |
| `rating` | `INTEGER` | required, between 1 and 5 (CHECK) |
| `comment` | `TEXT` | optional |

Then insert one review: customer 1 rates product 5 with 5 stars and the comment `Classic`.

## Objective
Translate requirements into types and constraints.

## Starter
```sql
-- CREATE TABLE reviews (...);
-- INSERT INTO reviews (...) VALUES (...);
```

## Solution
```sql
CREATE TABLE reviews (
    id          INTEGER PRIMARY KEY,
    product_id  INTEGER NOT NULL REFERENCES products(id),
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    rating      INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT
);

INSERT INTO reviews (product_id, customer_id, rating, comment)
VALUES (5, 1, 5, 'Classic');
```

## Explanation
`NOT NULL` makes columns required, `REFERENCES` creates foreign keys, and `CHECK` restricts the rating. The tests compare the table definition and its constraints with the reference design, and verify the inserted row.

## Hints
1. Each column is `name TYPE constraints`, separated by commas.
2. Required → `NOT NULL`; foreign key → `REFERENCES products(id)`.
3. `rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5)`.

## Tests
```test name="Columns, types, required and key"
SELECT name, type, "notnull", pk FROM pragma_table_info('reviews') ORDER BY cid;
```
```test name="Foreign keys"
SELECT "from", "table", "to" FROM pragma_foreign_key_list('reviews') ORDER BY "from";
```
```test name="Rating is checked"
SELECT sql LIKE '%CHECK%' AND sql LIKE '%rating%' FROM sqlite_schema WHERE name = 'reviews';
```
```test name="The review was inserted"
SELECT product_id, customer_id, rating, comment FROM reviews;
```
