## Aggregate functions

Aggregate functions turn many rows into one value:

```sql dataset=shop
SELECT COUNT(*)        AS products,
       MIN(price)      AS cheapest,
       MAX(price)      AS most_expensive,
       ROUND(AVG(price), 2) AS average_price,
       SUM(stock)      AS units_in_stock
FROM products;
```

`COUNT(*)` counts rows; `COUNT(column)` counts non-NULL values in that column; `COUNT(DISTINCT column)` counts different values. All aggregates except `COUNT(*)` ignore NULLs.

```sql dataset=shop
SELECT COUNT(*) AS customers, COUNT(city) AS with_city, COUNT(DISTINCT city) AS cities
FROM customers;
```

## GROUP BY

`GROUP BY` splits the rows into groups with the same value(s) and computes the aggregates **per group**:

```sql dataset=shop
SELECT category,
       COUNT(*) AS products,
       ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY category
ORDER BY avg_price DESC;
```

Rule: every selected column must either be in the `GROUP BY` or be inside an aggregate. Selecting `name` here would be meaningless — which product's name should a category row show? (SQLite tolerates it and picks an arbitrary row; PostgreSQL rejects it. Don't rely on it.)

## HAVING filters groups

`WHERE` runs **before** grouping and filters rows; `HAVING` runs **after** grouping and filters groups using aggregates:

```sql dataset=shop
SELECT city, COUNT(*) AS customers
FROM customers
WHERE city IS NOT NULL
GROUP BY city
HAVING COUNT(*) >= 2
ORDER BY customers DESC, city;
```

The logical order of evaluation is: `FROM` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY` → `LIMIT`. This explains many errors — for example, why `WHERE COUNT(*) > 1` is not allowed (groups don't exist yet during `WHERE`).

## Revenue per order

Aggregates work on expressions too:

```sql dataset=shop
SELECT order_id,
       SUM(quantity * unit_price) AS order_total,
       SUM(quantity) AS items
FROM order_items
GROUP BY order_id
ORDER BY order_total DESC
LIMIT 5;
```

```quiz id=sql-agg-q1 type=single skill=sql-aggregate
? You want categories whose average price is above 50. Where does the condition go?
- In `WHERE AVG(price) > 50`
+ In `HAVING AVG(price) > 50`
- In `ORDER BY`
> Conditions on aggregates filter groups, so they belong in HAVING.
```

```quiz id=sql-agg-q2 type=multiple skill=sql-aggregate
? A `customers` table has 10 rows; 1 has a NULL city. Which are true? Select all that apply.
+ `COUNT(*)` is 10
+ `COUNT(city)` is 9
- `COUNT(city)` is 10
> `COUNT(column)` skips NULLs; `COUNT(*)` counts rows.
```

```quiz id=sql-agg-q3 type=single skill=sql-aggregate
? Which clause is evaluated first?
+ `WHERE`
- `HAVING`
- `SELECT`
- `ORDER BY`
> FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT.
```

```exercise
sql-ex-group-by
```

> [!SUMMARY]
> - `COUNT`, `SUM`, `AVG`, `MIN`, `MAX` summarise rows; most ignore NULLs.
> - `GROUP BY` computes aggregates per group; select only grouped columns or aggregates.
> - `HAVING` filters groups; `WHERE` filters rows before grouping.
