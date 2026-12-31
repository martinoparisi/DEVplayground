## Più CTE di fila

Una clausola `WITH` può definire più risultati con un nome, ciascuno in grado di usare i precedenti. Le domande complesse diventano una sequenza di passi piccoli e verificabili:

```sql dataset=shop
WITH order_totals AS (
    SELECT o.id, o.customer_id, SUM(oi.quantity * oi.unit_price) AS total
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status = 'delivered'
    GROUP BY o.id
),
customer_totals AS (
    SELECT customer_id, COUNT(*) AS orders, SUM(total) AS spent
    FROM order_totals
    GROUP BY customer_id
)
SELECT c.name, ct.orders, ROUND(ct.spent, 2) AS spent
FROM customer_totals AS ct
JOIN customers AS c ON c.id = ct.customer_id
ORDER BY ct.spent DESC;
```

## WITH RECURSIVE

Una **CTE ricorsiva** fa riferimento a se stessa. Ha due parti unite da `UNION ALL`: un'**ancora** che produce le prime righe, e una parte **ricorsiva** che produce nuove righe a partire dalle precedenti, finché non restituisce più nulla:

```sql
WITH RECURSIVE counter(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM counter WHERE n < 5
)
SELECT n, n * n AS square FROM counter;
```

La condizione `WHERE n < 5` è essenziale: senza, la ricorsione non finisce mai.

```quiz id=sql2-rec-q1 type=single skill=sql2-cte
? In una CTE ricorsiva, che cosa ferma la ricorsione?
- La parola chiave `UNION ALL`
- Un `LIMIT` sull'ancora
+ La parte ricorsiva che non restituisce nuove righe (di solito a causa di una condizione `WHERE`)
- La fine della tabella
> Ogni passo riceve le righe prodotte dal passo precedente; quando un passo non produce nulla, la CTE è completa.
```

## Un calendario per riempire i buchi

I report raggruppati per mese saltano in silenzio i mesi senza dati. Genera ogni mese con una CTE ricorsiva, poi collegaci i dati con un `LEFT JOIN`:

```sql dataset=shop
WITH RECURSIVE months(month) AS (
    SELECT '2025-03-01'
    UNION ALL
    SELECT date(month, '+1 month') FROM months WHERE month < '2025-10-01'
),
sales AS (
    SELECT strftime('%Y-%m', o.ordered_on) AS ym, COUNT(DISTINCT o.id) AS orders
    FROM orders AS o
    WHERE o.status = 'delivered'
    GROUP BY ym
)
SELECT strftime('%Y-%m', m.month) AS month, COALESCE(s.orders, 0) AS delivered_orders
FROM months AS m
LEFT JOIN sales AS s ON s.ym = strftime('%Y-%m', m.month)
ORDER BY month;
```

I mesi senza consegne ora compaiono con 0 invece di sparire.

## Percorrere una gerarchia

La ricorsione percorre anche gli alberi memorizzati come riferimenti al genitore — categorie, cartelle, responsabili:

```sql
CREATE TABLE staff (id INTEGER PRIMARY KEY, name TEXT, manager_id INTEGER REFERENCES staff(id));
INSERT INTO staff VALUES (1, 'Ada', NULL), (2, 'Grace', 1), (3, 'Linus', 1), (4, 'Guido', 2), (5, 'Barbara', 4);

WITH RECURSIVE chain(id, name, depth) AS (
    SELECT id, name, 0 FROM staff WHERE manager_id IS NULL
    UNION ALL
    SELECT s.id, s.name, c.depth + 1
    FROM staff AS s
    JOIN chain AS c ON s.manager_id = c.id
)
SELECT substr('........', 1, depth * 2) || name AS org_chart, depth
FROM chain
ORDER BY id;
```

```quiz id=sql2-rec-q2 type=truefalse skill=sql2-cte
? Una CTE successiva nella stessa clausola `WITH` può usare le CTE definite prima.
= true
> Le CTE vengono definite in ordine; ognuna può riferirsi alle precedenti, ed è questo che rende possibili le query passo dopo passo.
```

```quiz id=sql2-rec-q3 type=fill skill=sql2-cte
? Completa: l'ancora e la parte ricorsiva di una CTE ricorsiva si combinano con `UNION ___`.
= ALL
> `UNION ALL` aggiunge le nuove righe di ogni passo. (Anche `UNION` semplice funziona, ma toglie i duplicati con un costo in più.)
```

```exercise
sql2-ex-calendar
```

> [!SUMMARY]
> - Concatena le CTE per costruire una query in passi leggibili.
> - `WITH RECURSIVE`: ancora `UNION ALL` passo ricorsivo, con una condizione di arresto.
> - Genera calendari o sequenze, poi collega i dati con `LEFT JOIN` per riempire i buchi con `COALESCE(…, 0)`.
> - I join ricorsivi percorrono gerarchie di riferimenti al genitore.
