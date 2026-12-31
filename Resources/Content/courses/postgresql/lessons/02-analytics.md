## CTEs: name your steps

A **common table expression** (`WITH name AS (…)`) gives a subquery a name, so a complex query reads as a sequence of steps:

```postgresql dataset=shop
WITH order_totals AS (
    SELECT o.id, o.customer_id, o.ordered_on, sum(oi.quantity * oi.unit_price) AS total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.id
),
customer_totals AS (
    SELECT customer_id, count(*) AS orders, sum(total) AS spent
    FROM order_totals
    GROUP BY customer_id
)
SELECT c.name, ct.orders, ct.spent
FROM customer_totals ct
JOIN customers c ON c.id = ct.customer_id
ORDER BY ct.spent DESC
LIMIT 5;
```

## Window functions

`GROUP BY` collapses rows into one per group. A **window function** computes across a set of related rows but keeps every row. The `OVER (…)` clause defines the window: `PARTITION BY` splits it into groups, `ORDER BY` orders it.

```postgresql dataset=shop
SELECT name,
       category,
       price,
       rank()       OVER (PARTITION BY category ORDER BY price DESC) AS rank_in_category,
       round(avg(price) OVER (PARTITION BY category), 2)              AS category_avg,
       price - min(price) OVER (PARTITION BY category)                 AS above_cheapest
FROM products
ORDER BY category, rank_in_category;
```

Common window functions: `row_number()` (1, 2, 3…), `rank()` (ties share a rank, then skip), `dense_rank()` (no gaps), `lag(x)`/`lead(x)` (previous/next row's value), and any aggregate (`sum`, `avg`, `count`) with `OVER`.

## Running totals

With `ORDER BY` inside `OVER`, an aggregate becomes cumulative:

```postgresql dataset=shop
SELECT o.ordered_on,
       sum(oi.quantity * oi.unit_price)                                     AS day_revenue,
       sum(sum(oi.quantity * oi.unit_price)) OVER (ORDER BY o.ordered_on)    AS running_total
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY o.ordered_on
ORDER BY o.ordered_on;
```

(The inner `sum` is the GROUP BY aggregate; the outer `sum(...) OVER` runs over the grouped rows.)

```quiz id=pg-an-q1 type=single skill=pg-analytics
? Prices 10, 8, 8, 5 sorted descending. What does `dense_rank()` give the 5?
+ 3
- 4
- 2
- 1
> dense_rank leaves no gaps: 10 → 1, 8 → 2, 8 → 2, 5 → 3 (rank() would give 4).
```

```quiz id=pg-an-q2 type=multiple skill=pg-analytics
? Which statements are true?
+ Window functions keep one output row per input row
+ `PARTITION BY` restarts the calculation for each group
- Window functions can be used in WHERE directly
+ A CTE can be referenced by later CTEs in the same WITH
> Window results are computed after WHERE; filter on them in an outer query or CTE.
```

```exercise
pg-ex-top-products
```

> [!SUMMARY]
> - `WITH` breaks complex queries into named steps.
> - Window functions (`rank`, `row_number`, `lag`, `sum … OVER`) compute across rows without collapsing them.
> - `PARTITION BY` groups the window; `ORDER BY` inside `OVER` makes aggregates cumulative.
