## Totali progressivi

Con `ORDER BY` dentro `OVER`, un'aggregazione come `SUM` diventa **cumulativa**: ogni riga vede le righe fino a se stessa.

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

## LAG e LEAD

`LAG(x)` legge `x` dalla riga **precedente** della finestra, `LEAD(x)` da quella successiva. Rendono facili i confronti tra un periodo e l'altro:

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

Il primo mese non ha una riga precedente, quindi `LAG` restituisce NULL (e così la sottrazione). `LAG(revenue, 1, 0)` userebbe invece 0.

Per cliente, `LAG` dice quanto tempo è passato dall'ordine precedente:

```sql dataset=shop
SELECT customer_id,
       ordered_on,
       LAG(ordered_on) OVER (PARTITION BY customer_id ORDER BY ordered_on) AS previous_order,
       CAST(julianday(ordered_on) - julianday(LAG(ordered_on) OVER (PARTITION BY customer_id ORDER BY ordered_on)) AS INTEGER) AS days_between
FROM orders
WHERE customer_id IN (1, 3, 6)
ORDER BY customer_id, ordered_on;
```

## Frame: finestre mobili

Per default una finestra ordinata va «dalla prima riga a quella corrente». Un **frame** sceglie un intervallo diverso — per esempio la riga corrente e le due precedenti, per una media mobile:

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
? Che cosa restituisce `LAG(price) OVER (ORDER BY id)` per la riga con l'`id` più piccolo?
- 0
+ NULL
- Il prezzo della stessa riga
- Un errore
> Non c'è una riga precedente, quindi LAG restituisce NULL a meno che tu non passi un valore predefinito come terzo argomento.
```

```quiz id=sql2-run-q2 type=truefalse skill=sql2-windows
? `SUM(x) OVER (ORDER BY day)` restituisce lo stesso totale su ogni riga.
= false
> Con ORDER BY il frame predefinito termina alla riga corrente, quindi la somma si accumula: un totale progressivo. Senza ORDER BY sarebbe il totale dell'intera finestra su ogni riga.
```

```quiz id=sql2-run-q3 type=fill skill=sql2-windows
? Completa il frame per «questa riga e le 6 precedenti»: `ROWS BETWEEN 6 ___ AND CURRENT ROW`
= PRECEDING
> `n PRECEDING` fa iniziare il frame n righe prima di quella corrente.
```

```exercise
sql2-ex-monthly-trend
```

> [!SUMMARY]
> - `SUM(x) OVER (ORDER BY …)` è un totale progressivo.
> - `LAG`/`LEAD` leggono le righe vicine; NULL ai bordi a meno che tu non dia un valore predefinito.
> - I frame (`ROWS BETWEEN n PRECEDING AND CURRENT ROW`) definiscono finestre mobili.
