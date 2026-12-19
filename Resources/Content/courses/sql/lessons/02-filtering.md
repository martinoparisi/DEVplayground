## WHERE

`WHERE` keeps only the rows for which a condition is true:

```sql dataset=shop
SELECT name, price
FROM products
WHERE category = 'Books' AND price < 35;
```

Comparison operators are `=`, `<>` (or `!=`), `<`, `<=`, `>`, `>=`. Combine conditions with `AND`, `OR` and `NOT`, using parentheses when mixing `AND` and `OR`:

```sql dataset=shop
SELECT name, category, price
FROM products
WHERE (category = 'Books' OR category = 'Stationery') AND price > 10;
```

## Convenient operators

| Operator | Example | Meaning |
|----------|---------|---------|
| `IN` | `status IN ('pending', 'shipped')` | Matches any value in the list |
| `BETWEEN` | `price BETWEEN 10 AND 50` | Inclusive range |
| `LIKE` | `email LIKE '%@example.com'` | Pattern: `%` any text, `_` one character |
| `IS NULL` | `city IS NULL` | Missing value |

```sql dataset=shop
SELECT id, ordered_on, status
FROM orders
WHERE status IN ('pending', 'shipped')
  AND ordered_on BETWEEN '2025-04-01' AND '2025-12-31';
```

Dates stored as ISO text (`YYYY-MM-DD`) compare correctly as strings — one reason ISO format is the standard.

## NULL is not a value

`NULL` means "unknown" or "missing". Any comparison with `NULL` — even `NULL = NULL` — is not true, so `WHERE city = NULL` matches nothing. Use `IS NULL` / `IS NOT NULL`:

```sql dataset=shop
SELECT name FROM customers WHERE city IS NULL;
```

> [!MISTAKE] `= NULL`
> `WHERE city = NULL` silently returns zero rows. The database isn't broken — the comparison is unknown, and unknown is treated as false.

## ORDER BY and LIMIT

`ORDER BY` sorts the result (ascending by default, `DESC` for descending). Several columns break ties. `LIMIT` keeps the first *n* rows — together they answer "top N" questions:

```sql dataset=shop
SELECT name, price
FROM products
ORDER BY price DESC, name
LIMIT 5;
```

The clauses must appear in this order: `SELECT … FROM … WHERE … ORDER BY … LIMIT`.

```quiz id=sql-filter-q1 type=single skill=sql-filter
? Which condition finds customers whose email ends in `@example.com`?
- `email = '@example.com'`
+ `email LIKE '%@example.com'`
- `email LIKE '@example.com%'`
- `email IN '@example.com'`
> `%` matches any text before the domain.
```

```quiz id=sql-filter-q2 type=single skill=sql-filter
? How many rows does `SELECT * FROM customers WHERE city = NULL;` return?
+ Always zero
- The customers without a city
- All customers
> Comparisons with NULL are never true; use `IS NULL`.
```

```quiz id=sql-filter-q3 type=multiple skill=sql-filter
? Which are equivalent to `price BETWEEN 10 AND 20`? Select all that apply.
+ `price >= 10 AND price <= 20`
- `price > 10 AND price < 20`
+ `NOT (price < 10 OR price > 20)`
> BETWEEN includes both ends.
```

```exercise
sql-ex-filter
```

> [!SUMMARY]
> - `WHERE` filters rows; combine with `AND`/`OR`/`NOT` and parentheses.
> - `IN`, `BETWEEN`, `LIKE` shorten common conditions.
> - Test missing values with `IS NULL`, never `= NULL`.
> - `ORDER BY … [DESC]` sorts; `LIMIT n` keeps the first n rows.
