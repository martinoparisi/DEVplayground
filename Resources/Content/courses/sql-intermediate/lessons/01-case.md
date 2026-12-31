## CASE: if/else inside a query

`CASE` evaluates conditions in order and returns the value of the first one that matches — like `if`/`else if`/`else`, but as an expression you can use anywhere a value fits:

```sql dataset=shop
SELECT name,
       price,
       CASE
           WHEN price >= 200 THEN 'premium'
           WHEN price >= 30  THEN 'standard'
           ELSE 'budget'
       END AS tier
FROM products
ORDER BY price DESC;
```

Conditions are checked top to bottom, so `price >= 30` only sees products that weren't already premium. Without `ELSE`, unmatched rows get `NULL`.

## NULL means "unknown"

`NULL` is not a value but the absence of one. Any comparison with it is *unknown*, so `city = NULL` never matches — use `IS NULL`. `COALESCE` returns its first non-NULL argument, a handy default:

```sql dataset=shop
SELECT name,
       city,
       COALESCE(city, 'not provided') AS city_label,
       city IS NULL AS missing_city
FROM customers
WHERE city IS NULL OR city = 'Boston';
```

Aggregates skip NULLs: `COUNT(city)` counts known cities, `COUNT(*)` counts rows.

```sql dataset=shop
SELECT COUNT(*) AS customers, COUNT(city) AS with_city, COUNT(DISTINCT city) AS cities
FROM customers;
```

`NULLIF(a, b)` returns NULL when `a = b`: it is the classic guard against division by zero — `x / NULLIF(y, 0)` gives NULL instead of an error.

```quiz id=sql2-case-q1 type=single skill=sql2-case
? Which condition finds customers without a city?
- `WHERE city = NULL`
+ `WHERE city IS NULL`
- `WHERE city = ''`
- `WHERE NOT city`
> Comparisons with NULL are never true; `IS NULL` tests for the missing value itself.
```

## Conditional aggregation

Put `CASE` **inside** an aggregate to compute several filtered totals in one pass — a pivot table in plain SQL:

```sql dataset=shop
SELECT c.name,
       COUNT(*) AS orders,
       SUM(CASE WHEN o.status = 'delivered' THEN 1 ELSE 0 END) AS delivered,
       SUM(CASE WHEN o.status IN ('pending', 'shipped') THEN 1 ELSE 0 END) AS open
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY orders DESC, c.name;
```

SQLite and PostgreSQL also accept the shorter `COUNT(*) FILTER (WHERE o.status = 'delivered')`.

```quiz id=sql2-case-q2 type=truefalse skill=sql2-case
? `COUNT(city)` and `COUNT(*)` always return the same number.
= false
> `COUNT(city)` ignores rows where `city` is NULL; `COUNT(*)` counts every row.
```

```quiz id=sql2-case-q3 type=fill skill=sql2-case
? Complete to show `0` instead of NULL for products never sold: `___(SUM(oi.quantity), 0)`
= COALESCE
> `COALESCE` returns the first non-NULL argument, so a NULL sum becomes 0.
```

```exercise
sql2-ex-order-sizes
```

> [!SUMMARY]
> - `CASE WHEN … THEN … ELSE … END` classifies rows; the first matching branch wins.
> - NULL is unknown: test with `IS NULL`, replace with `COALESCE`, guard divisions with `NULLIF`.
> - `SUM(CASE WHEN … THEN 1 ELSE 0 END)` counts per condition inside one `GROUP BY`.
