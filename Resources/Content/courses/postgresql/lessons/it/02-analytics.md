## CTE: dai un nome ai passi

Una **common table expression** (`WITH nome AS (…)`) dà un nome a una subquery, così una query complessa si legge come una sequenza di passi:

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

## Funzioni finestra

`GROUP BY` comprime le righe in una per gruppo. Una **funzione finestra** calcola su un insieme di righe collegate ma mantiene ogni riga. La clausola `OVER (…)` definisce la finestra: `PARTITION BY` la divide in gruppi, `ORDER BY` la ordina.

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

Funzioni finestra comuni: `row_number()` (1, 2, 3…), `rank()` (le parità condividono la posizione, poi un salto), `dense_rank()` (nessun salto), `lag(x)`/`lead(x)` (il valore della riga precedente/successiva), e qualsiasi aggregazione (`sum`, `avg`, `count`) con `OVER`.

## Totali progressivi

Con `ORDER BY` dentro `OVER`, un'aggregazione diventa cumulativa:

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

(La `sum` interna è l'aggregazione del GROUP BY; la `sum(...) OVER` esterna lavora sulle righe raggruppate.)

```quiz id=pg-an-q1 type=single skill=pg-analytics
? Prezzi 10, 8, 8, 5 in ordine decrescente. Che cosa dà `dense_rank()` al 5?
+ 3
- 4
- 2
- 1
> dense_rank non lascia salti: 10 → 1, 8 → 2, 8 → 2, 5 → 3 (rank() darebbe 4).
```

```quiz id=pg-an-q2 type=multiple skill=pg-analytics
? Quali affermazioni sono vere?
+ Le funzioni finestra mantengono una riga di output per ogni riga di input
+ `PARTITION BY` fa ripartire il calcolo per ogni gruppo
- Le funzioni finestra si possono usare direttamente nel WHERE
+ Una CTE può essere riferita dalle CTE successive nello stesso WITH
> I risultati delle finestre vengono calcolati dopo il WHERE; filtrali in una query esterna o in una CTE.
```

```exercise
pg-ex-top-products
```

> [!SUMMARY]
> - `WITH` scompone le query complesse in passi con un nome.
> - Le funzioni finestra (`rank`, `row_number`, `lag`, `sum … OVER`) calcolano tra le righe senza comprimerle.
> - `PARTITION BY` raggruppa la finestra; `ORDER BY` dentro `OVER` rende cumulative le aggregazioni.
