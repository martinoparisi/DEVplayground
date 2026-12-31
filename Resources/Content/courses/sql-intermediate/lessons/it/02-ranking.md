## Tenere ogni riga

`GROUP BY` comprime le righe: una riga di output per gruppo. Una **funzione finestra** calcola su un insieme di righe collegate — la *finestra* — ma mantiene ogni riga nel risultato. La clausola `OVER (...)` definisce la finestra:

```sql dataset=shop
SELECT name,
       category,
       price,
       AVG(price) OVER (PARTITION BY category) AS category_avg,
       ROUND(price - AVG(price) OVER (PARTITION BY category), 2) AS diff
FROM products
ORDER BY category, price DESC;
```

`PARTITION BY category` divide le righe in gruppi; ogni prodotto viene confrontato con la media della propria categoria, e non viene compresso nulla.

## Classifiche

Aggiungi `ORDER BY` dentro `OVER` per numerare le righe all'interno di ogni partizione:

```sql dataset=shop
SELECT category,
       name,
       price,
       ROW_NUMBER() OVER (PARTITION BY category ORDER BY price DESC) AS row_num,
       RANK()       OVER (ORDER BY price DESC) AS overall_rank
FROM products
ORDER BY category, row_num;
```

Le tre funzioni di classifica differiscono solo sulle **parità**:

| funzione | valori per i punteggi 30, 30, 27 |
|---|---|
| `ROW_NUMBER()` | 1, 2, 3 — sempre unici |
| `RANK()` | 1, 1, 3 — le parità condividono, poi un salto |
| `DENSE_RANK()` | 1, 1, 2 — le parità condividono, nessun salto |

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

## I primi N per gruppo

Un classico: «il prodotto più venduto **in ogni** categoria». Le funzioni finestra non possono comparire nel `WHERE` (vengono calcolate dopo), quindi fai la classifica in una CTE e filtra all'esterno:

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

Le funzioni finestra vengono eseguite **dopo** il `GROUP BY`, quindi possono classificare valori aggregati come `SUM(oi.quantity)`.

```quiz id=sql2-rank-q1 type=single skill=sql2-windows
? Punteggi 90, 85, 85, 70. Che cosa dà `DENSE_RANK()` al punteggio 70?
- 4
+ 3
- 2
- NULL
> DENSE_RANK non lascia salti: 90 → 1, 85 → 2, 85 → 2, 70 → 3. RANK darebbe 4.
```

```quiz id=sql2-rank-q2 type=truefalse skill=sql2-windows
? Puoi scrivere `WHERE ROW_NUMBER() OVER (...) = 1` per tenere la prima riga di ogni gruppo.
= false
> Le funzioni finestra vengono valutate dopo il `WHERE`. Calcolale in una subquery o in una CTE, poi filtra.
```

```quiz id=sql2-rank-q3 type=fill skill=sql2-windows
? Completa in modo che la numerazione riparta per ogni cliente: `ROW_NUMBER() OVER (___ BY customer_id ORDER BY ordered_on)`
= PARTITION
> `PARTITION BY` divide le righe in finestre indipendenti.
```

```exercise
sql2-ex-top-products
```

> [!SUMMARY]
> - `fn() OVER (PARTITION BY … ORDER BY …)` calcola per finestra e mantiene ogni riga.
> - `ROW_NUMBER`, `RANK` e `DENSE_RANK` differiscono solo sulle parità.
> - Per «i primi N per gruppo», fai la classifica in una CTE, poi filtra con `WHERE`.
