## Running totals

With `ORDER BY` inside `OVER`, an aggregate like `SUM` becomes **cumulative**: each row sees the rows up to itself.

```sql dataset=shop
WITH daily AS (
    SELECT o.ordered_on AS day, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.ordered_on
)
SELECT day,
       revenue,
       ROUND(SUM(revenue) OVER (ORDER BY day), 2) AS running_total
FROM daily
ORDER BY day;
```

## LAG and LEAD

`LAG(x)` reads `x` from the **previous** row of the window, `LEAD(x)` from the next one. They make period-over-period comparisons easy:

```sql dataset=shop
WITH monthly AS (
    SELECT strftime('%Y-%m', o.ordered_on) AS month,
           ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY month
)
SELECT month,
       revenue,
       LAG(revenue) OVER (ORDER BY month) AS previous,
       ROUND(revenue - LAG(revenue) OVER (ORDER BY month), 2) AS change
FROM monthly
ORDER BY month;
```

The first month has no previous row, so `LAG` returns NULL (and so does the subtraction). `LAG(revenue, 1, 0)` would use 0 instead.

Per customer, `LAG` tells how long it has been since their previous order:

```sql dataset=shop
SELECT customer_id,
       ordered_on,
       LAG(ordered_on) OVER (PARTITION BY customer_id ORDER BY ordered_on) AS previous_order,
       CAST(julianday(ordered_on) - julianday(LAG(ordered_on) OVER (PARTITION BY customer_id ORDER BY ordered_on)) AS INTEGER) AS days_between
FROM orders
WHERE customer_id IN (1, 3, 6)
ORDER BY customer_id, ordered_on;
```

## Frames: moving windows

By default an ordered window spans "from the first row to the current one". A **frame** chooses a different range — for example the current row and the two before it, for a moving average:

```sql dataset=shop
WITH sizes AS (
    SELECT o.id, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    GROUP BY o.id
)
SELECT id,
       total,
       ROUND(AVG(total) OVER (ORDER BY id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3
FROM sizes
ORDER BY id;
```

```quiz id=sql2-run-q1 type=single skill=sql2-windows
? What does `LAG(price) OVER (ORDER BY id)` return for the row with the smallest `id`?
- 0
+ NULL
- The same row's price
- An error
> There is no previous row, so LAG returns NULL unless you pass a default as third argument.
```

```quiz id=sql2-run-q2 type=truefalse skill=sql2-windows
? `SUM(x) OVER (ORDER BY day)` returns the same total on every row.
= false
> With ORDER BY the default frame ends at the current row, so the sum accumulates: a running total. Without ORDER BY it would be the total of the whole window on every row.
```

```quiz id=sql2-run-q3 type=fill skill=sql2-windows
? Complete the frame for "this row and the 6 before it": `ROWS BETWEEN 6 ___ AND CURRENT ROW`
= PRECEDING
> `n PRECEDING` starts the frame n rows before the current one.
```

```exercise
sql2-ex-monthly-trend
```

> [!SUMMARY]
> - `SUM(x) OVER (ORDER BY …)` is a running total.
> - `LAG`/`LEAD` read neighbouring rows; NULL at the edges unless you give a default.
> - Frames (`ROWS BETWEEN n PRECEDING AND CURRENT ROW`) define moving windows.
