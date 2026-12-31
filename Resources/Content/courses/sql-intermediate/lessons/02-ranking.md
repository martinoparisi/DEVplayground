## Keeping every row

`GROUP BY` collapses rows: one output row per group. A **window function** computes over a set of related rows — the *window* — but keeps every row in the result. The `OVER (...)` clause defines the window:

```sql dataset=shop
SELECT name,
       category,
       price,
       AVG(price) OVER (PARTITION BY category) AS category_avg,
       ROUND(price - AVG(price) OVER (PARTITION BY category), 2) AS diff
FROM products
ORDER BY category, price DESC;
```

`PARTITION BY category` splits the rows into groups; each product is compared with the average of its own category, and nothing is collapsed.

## Ranking

Add `ORDER BY` inside `OVER` to number rows within each partition:

```sql dataset=shop
SELECT category,
       name,
       price,
       ROW_NUMBER() OVER (PARTITION BY category ORDER BY price DESC) AS row_num,
       RANK()       OVER (ORDER BY price DESC) AS overall_rank
FROM products
ORDER BY category, row_num;
```

The three ranking functions differ only on **ties**:

| function | values for scores 30, 30, 27 |
|---|---|
| `ROW_NUMBER()` | 1, 2, 3 — always unique |
| `RANK()` | 1, 1, 3 — ties share, then a gap |
| `DENSE_RANK()` | 1, 1, 2 — ties share, no gap |

```sql dataset=school
SELECT s.name, e.grade,
       ROW_NUMBER() OVER (ORDER BY e.grade DESC) AS row_num,
       RANK()       OVER (ORDER BY e.grade DESC) AS rank,
       DENSE_RANK() OVER (ORDER BY e.grade DESC) AS dense
FROM enrollments AS e
JOIN students AS s ON s.id = e.student_id
WHERE e.grade IS NOT NULL
ORDER BY e.grade DESC, s.name;
```

## Top N per group

A classic: "the best-selling product **in each** category". Window functions can't appear in `WHERE` (they're computed after it), so rank in a CTE and filter outside:

```sql dataset=shop
WITH sales AS (
    SELECT p.category, p.name, SUM(oi.quantity) AS units,
           RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity) DESC) AS pos
    FROM order_items AS oi
    JOIN products AS p ON p.id = oi.product_id
    GROUP BY p.id
)
SELECT category, name, units
FROM sales
WHERE pos = 1
ORDER BY category;
```

Window functions run **after** `GROUP BY`, so they can rank aggregated values like `SUM(oi.quantity)`.

```quiz id=sql2-rank-q1 type=single skill=sql2-windows
? Scores 90, 85, 85, 70. What does `DENSE_RANK()` give the score 70?
- 4
+ 3
- 2
- NULL
> DENSE_RANK doesn't leave gaps: 90 → 1, 85 → 2, 85 → 2, 70 → 3. RANK would give 4.
```

```quiz id=sql2-rank-q2 type=truefalse skill=sql2-windows
? You can write `WHERE ROW_NUMBER() OVER (...) = 1` to keep the first row of each group.
= false
> Window functions are evaluated after `WHERE`. Compute them in a subquery or CTE, then filter.
```

```quiz id=sql2-rank-q3 type=fill skill=sql2-windows
? Complete so numbering restarts for each customer: `ROW_NUMBER() OVER (___ BY customer_id ORDER BY ordered_on)`
= PARTITION
> `PARTITION BY` splits the rows into independent windows.
```

```exercise
sql2-ex-top-products
```

> [!SUMMARY]
> - `fn() OVER (PARTITION BY … ORDER BY …)` computes per window and keeps every row.
> - `ROW_NUMBER`, `RANK` and `DENSE_RANK` differ only on ties.
> - For "top N per group", rank in a CTE, then filter with `WHERE`.
