## Aggregates with a MySQL flavour

MySQL has handy functions for reports. These examples use the shop dataset.

```mysql dataset=shop
SELECT category,
       COUNT(*)                                         AS products,
       ROUND(AVG(price), 2)                             AS avg_price,
       GROUP_CONCAT(name ORDER BY price DESC SEPARATOR ' | ') AS by_price
FROM products
GROUP BY category
ORDER BY products DESC, category;
```

`GROUP_CONCAT` joins the values of each group into one string — perfect for compact reports.

## Conditional aggregation

`IF(cond, a, b)` (MySQL-specific) or the standard `CASE WHEN` inside an aggregate counts or sums only some rows. This pivots order statuses into columns:

```mysql dataset=shop
SELECT c.city,
       COUNT(o.id)                                      AS orders,
       SUM(IF(o.status = 'delivered', 1, 0))            AS delivered,
       SUM(CASE WHEN o.status IN ('pending', 'shipped') THEN 1 ELSE 0 END) AS open_orders
FROM customers c
JOIN orders o ON o.customer_id = c.id
WHERE c.city IS NOT NULL
GROUP BY c.city
ORDER BY orders DESC, c.city;
```

## Dates and formatting

```mysql dataset=shop
SELECT DATE_FORMAT(ordered_on, '%Y-%m') AS month,
       COUNT(*)                         AS orders,
       FORMAT(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY month
ORDER BY month;
```

`DATE_FORMAT` (MySQL) is like `strftime`; `FORMAT(n, 2)` adds thousands separators. `DATEDIFF`, `DATE_ADD(d, INTERVAL 7 DAY)` and `YEAR()`/`MONTH()` cover most date arithmetic. (The shop dataset stores dates as strings in `YYYY-MM-DD` form, which MySQL converts automatically.)

```quiz id=my-rep-q1 type=single skill=my-reporting
? Which expression lists every product name of a category in one cell, alphabetically?
+ `GROUP_CONCAT(name ORDER BY name)`
- `STRING_AGG(name)` (MySQL)
- `CONCAT_ALL(name)`
- `JOIN(name, ',')`
> GROUP_CONCAT is MySQL's string aggregation (PostgreSQL calls it string_agg).
```

```quiz id=my-rep-q2 type=single skill=my-reporting
? What does `SUM(IF(status = 'pending', 1, 0))` compute per group?
+ The number of pending rows
- The total of all rows
- 1 if any row is pending
- The percentage of pending rows
> Each pending row contributes 1, the others 0.
```

```exercise
my-ex-category-report
```

> [!SUMMARY]
> - `GROUP_CONCAT` builds lists per group; `IF`/`CASE` inside aggregates count conditionally.
> - `DATE_FORMAT`, `DATE_ADD`, `DATEDIFF` handle dates; `FORMAT` and `ROUND` format numbers.
