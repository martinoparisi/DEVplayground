## Dates in SQLite

SQLite stores dates as text in ISO format (`YYYY-MM-DD`), which sorts and compares correctly. Date functions read and produce that format:

```sql
SELECT date('2025-03-31', '+1 month')  AS plus_month,
       date('2025-03-15', 'start of month') AS month_start,
       date('2025-03-15', '+7 days')   AS next_week,
       strftime('%Y', '2025-03-15')    AS year,
       strftime('%w', '2025-03-15')    AS weekday_0_sunday,
       julianday('2025-12-25') - julianday('2025-03-15') AS days_between;
```

`strftime(format, date)` extracts parts or formats a date: `%Y` year, `%m` month, `%d` day, `%w` weekday (0 = Sunday). `julianday` turns a date into a number of days, so subtracting two of them measures intervals.

> [!NOTE] Other databases
> PostgreSQL and MySQL have real date types and different functions (`date_trunc`, `EXTRACT`, `DATE_FORMAT`, `INTERVAL '1 month'`). The ideas are the same; the spelling changes.

## Grouping by period

```sql dataset=shop
SELECT strftime('%Y-%m', ordered_on) AS month,
       COUNT(*) AS orders,
       SUM(status = 'cancelled') AS cancelled
FROM orders
GROUP BY month
ORDER BY month;
```

In SQLite a comparison is 1 or 0, so `SUM(status = 'cancelled')` counts the matching rows.

How long after joining did each customer place their first order?

```sql dataset=shop
SELECT c.name,
       c.joined_on,
       MIN(o.ordered_on) AS first_order,
       CAST(julianday(MIN(o.ordered_on)) - julianday(c.joined_on) AS INTEGER) AS days_to_first_order
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY days_to_first_order;
```

```quiz id=sql2-date-q1 type=single skill=sql2-functions
? Which expression gives `'2025-07'` for the date `'2025-07-14'`?
- `strftime('%m-%Y', '2025-07-14')`
+ `strftime('%Y-%m', '2025-07-14')`
- `date('2025-07-14', 'start of month')`
- `substr('2025-07-14', 1, 4)`
> `%Y-%m` formats year and month; `start of month` would give `2025-07-01`.
```

## Working with text

```sql dataset=shop
SELECT name,
       upper(substr(name, 1, 1)) || lower(substr(name, 2)) AS tidy,
       length(name) AS chars,
       substr(email, instr(email, '@') + 1) AS domain,
       replace(name, ' ', '_') AS slug,
       trim('  padded  ') AS trimmed
FROM customers
WHERE name LIKE '%a%' COLLATE NOCASE
ORDER BY name
LIMIT 4;
```

`||` concatenates, `substr(text, start, length)` cuts (positions start at 1), `instr` finds a substring's position, and `LIKE` matches patterns: `%` any sequence, `_` one character.

```quiz id=sql2-date-q2 type=truefalse skill=sql2-functions
? In SQLite, comparing ISO date strings like `'2025-03-01' < '2025-10-01'` gives the right chronological answer.
= true
> ISO dates are written from the largest unit to the smallest with fixed widths, so text order equals time order.
```

```quiz id=sql2-date-q3 type=fill skill=sql2-functions
? Complete to get the part of `email` after the `@`: `substr(email, ___(email, '@') + 1)`
= instr
> `instr` returns the position of the `@`; the domain starts one character later.
```

```exercise
sql2-ex-cohorts
```

> [!SUMMARY]
> - Dates are ISO text in SQLite: `date()` shifts them, `strftime()` formats them, `julianday()` measures intervals.
> - Group by `strftime('%Y-%m', date)` for monthly reports.
> - Text: `||`, `substr`, `instr`, `replace`, `upper`/`lower`, `trim`, `LIKE`.
