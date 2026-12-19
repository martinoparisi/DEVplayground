## Aggregazioni al gusto MySQL

MySQL ha funzioni comode per i report. Questi esempi usano il dataset del negozio.

```mysql dataset=shop
SELECT category,
       COUNT(*)                                         AS products,
       ROUND(AVG(price), 2)                             AS avg_price,
       GROUP_CONCAT(name ORDER BY price DESC SEPARATOR ' | ') AS by_price
FROM products
GROUP BY category
ORDER BY products DESC, category;
```

`GROUP_CONCAT` unisce i valori di ogni gruppo in un'unica stringa — perfetto per report compatti.

## Aggregazione condizionale

`IF(cond, a, b)` (specifico di MySQL) o lo standard `CASE WHEN` dentro un'aggregazione conta o somma solo alcune righe. Questo trasforma gli stati degli ordini in colonne:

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

## Date e formattazione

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

`DATE_FORMAT` (MySQL) è come `strftime`; `FORMAT(n, 2)` aggiunge i separatori delle migliaia. `DATEDIFF`, `DATE_ADD(d, INTERVAL 7 DAY)` e `YEAR()`/`MONTH()` coprono quasi tutta l'aritmetica sulle date. (Il dataset del negozio memorizza le date come stringhe nella forma `YYYY-MM-DD`, che MySQL converte automaticamente.)

```quiz id=my-rep-q1 type=single skill=my-reporting
? Quale espressione elenca in una sola cella, in ordine alfabetico, ogni nome di prodotto di una categoria?
+ `GROUP_CONCAT(name ORDER BY name)`
- `STRING_AGG(name)` (MySQL)
- `CONCAT_ALL(name)`
- `JOIN(name, ',')`
> GROUP_CONCAT è l'aggregazione di stringhe di MySQL (PostgreSQL la chiama string_agg).
```

```quiz id=my-rep-q2 type=single skill=my-reporting
? Che cosa calcola per gruppo `SUM(IF(status = 'pending', 1, 0))`?
+ Il numero di righe in attesa
- Il totale di tutte le righe
- 1 se almeno una riga è in attesa
- La percentuale di righe in attesa
> Ogni riga in attesa contribuisce con 1, le altre con 0.
```

```exercise
my-ex-category-report
```

> [!SUMMARY]
> - `GROUP_CONCAT` costruisce elenchi per gruppo; `IF`/`CASE` dentro le aggregazioni contano in modo condizionale.
> - `DATE_FORMAT`, `DATE_ADD`, `DATEDIFF` gestiscono le date; `FORMAT` e `ROUND` formattano i numeri.
