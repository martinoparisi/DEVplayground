## Funzioni di aggregazione

Le funzioni di aggregazione trasformano molte righe in un solo valore:

```sql dataset=shop
SELECT COUNT(*)        AS products,
       MIN(price)      AS cheapest,
       MAX(price)      AS most_expensive,
       ROUND(AVG(price), 2) AS average_price,
       SUM(stock)      AS units_in_stock
FROM products;
```

`COUNT(*)` conta le righe; `COUNT(colonna)` conta i valori non NULL di quella colonna; `COUNT(DISTINCT colonna)` conta i valori diversi. Tutte le aggregazioni tranne `COUNT(*)` ignorano i NULL.

```sql dataset=shop
SELECT COUNT(*) AS customers, COUNT(city) AS with_city, COUNT(DISTINCT city) AS cities
FROM customers;
```

## GROUP BY

`GROUP BY` divide le righe in gruppi con lo stesso valore (o gli stessi valori) e calcola le aggregazioni **per gruppo**:

```sql dataset=shop
SELECT category,
       COUNT(*) AS products,
       ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY category
ORDER BY avg_price DESC;
```

Regola: ogni colonna selezionata deve stare nel `GROUP BY` oppure dentro un'aggregazione. Selezionare `name` qui non avrebbe senso — il nome di quale prodotto dovrebbe mostrare la riga di una categoria? (SQLite lo tollera e sceglie una riga a caso; PostgreSQL lo rifiuta. Non contarci.)

## HAVING filtra i gruppi

`WHERE` viene eseguito **prima** del raggruppamento e filtra le righe; `HAVING` viene eseguito **dopo** e filtra i gruppi usando le aggregazioni:

```sql dataset=shop
SELECT city, COUNT(*) AS customers
FROM customers
WHERE city IS NOT NULL
GROUP BY city
HAVING COUNT(*) >= 2
ORDER BY customers DESC, city;
```

L'ordine logico di valutazione è: `FROM` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY` → `LIMIT`. Questo spiega molti errori — per esempio perché `WHERE COUNT(*) > 1` non è ammesso (durante il `WHERE` i gruppi non esistono ancora).

## Incasso per ordine

Le aggregazioni funzionano anche sulle espressioni:

```sql dataset=shop
SELECT order_id,
       SUM(quantity * unit_price) AS order_total,
       SUM(quantity) AS items
FROM order_items
GROUP BY order_id
ORDER BY order_total DESC
LIMIT 5;
```

```quiz id=sql-agg-q1 type=single skill=sql-aggregate
? Vuoi le categorie con prezzo medio superiore a 50. Dove va la condizione?
- In `WHERE AVG(price) > 50`
+ In `HAVING AVG(price) > 50`
- In `ORDER BY`
> Le condizioni sulle aggregazioni filtrano i gruppi, quindi vanno in HAVING.
```

```quiz id=sql-agg-q2 type=multiple skill=sql-aggregate
? Una tabella `customers` ha 10 righe; una ha la città NULL. Quali affermazioni sono vere? Seleziona tutte le risposte corrette.
+ `COUNT(*)` vale 10
+ `COUNT(city)` vale 9
- `COUNT(city)` vale 10
> `COUNT(colonna)` salta i NULL; `COUNT(*)` conta le righe.
```

```quiz id=sql-agg-q3 type=single skill=sql-aggregate
? Quale clausola viene valutata per prima?
+ `WHERE`
- `HAVING`
- `SELECT`
- `ORDER BY`
> FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT.
```

```exercise
sql-ex-group-by
```

> [!SUMMARY]
> - `COUNT`, `SUM`, `AVG`, `MIN`, `MAX` riassumono le righe; quasi tutte ignorano i NULL.
> - `GROUP BY` calcola le aggregazioni per gruppo; seleziona solo colonne raggruppate o aggregazioni.
> - `HAVING` filtra i gruppi; `WHERE` filtra le righe prima del raggruppamento.
