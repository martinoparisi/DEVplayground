## CASE: if/else dentro una query

`CASE` valuta le condizioni in ordine e restituisce il valore della prima che corrisponde — come `if`/`else if`/`else`, ma come espressione utilizzabile ovunque vada bene un valore:

```sql dataset=shop
SELECT name,
       price,
       CASE
           WHEN price >= 200 THEN 'premium'
           WHEN price >= 30  THEN 'standard'
           ELSE 'budget'
       END AS tier
FROM products
ORDER BY price DESC;
```

Le condizioni vengono controllate dall'alto in basso, quindi `price >= 30` vede solo i prodotti che non erano già premium. Senza `ELSE`, le righe senza corrispondenza ricevono `NULL`.

## NULL significa «sconosciuto»

`NULL` non è un valore ma la sua assenza. Qualsiasi confronto con esso è *sconosciuto*, quindi `city = NULL` non corrisponde mai — usa `IS NULL`. `COALESCE` restituisce il suo primo argomento non NULL, un comodo valore predefinito:

```sql dataset=shop
SELECT name,
       city,
       COALESCE(city, 'not provided') AS city_label,
       city IS NULL AS missing_city
FROM customers
WHERE city IS NULL OR city = 'Boston';
```

Le aggregazioni saltano i NULL: `COUNT(city)` conta le città note, `COUNT(*)` conta le righe.

```sql dataset=shop
SELECT COUNT(*) AS customers, COUNT(city) AS with_city, COUNT(DISTINCT city) AS cities
FROM customers;
```

`NULLIF(a, b)` restituisce NULL quando `a = b`: è la classica protezione contro la divisione per zero — `x / NULLIF(y, 0)` dà NULL invece di un errore.

```quiz id=sql2-case-q1 type=single skill=sql2-case
? Quale condizione trova i clienti senza città?
- `WHERE city = NULL`
+ `WHERE city IS NULL`
- `WHERE city = ''`
- `WHERE NOT city`
> I confronti con NULL non sono mai veri; `IS NULL` verifica proprio il valore mancante.
```

## Aggregazione condizionale

Metti `CASE` **dentro** un'aggregazione per calcolare più totali filtrati in una sola passata — una tabella pivot in SQL semplice:

```sql dataset=shop
SELECT c.name,
       COUNT(*) AS orders,
       SUM(CASE WHEN o.status = 'delivered' THEN 1 ELSE 0 END) AS delivered,
       SUM(CASE WHEN o.status IN ('pending', 'shipped') THEN 1 ELSE 0 END) AS open
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY orders DESC, c.name;
```

SQLite e PostgreSQL accettano anche la forma più breve `COUNT(*) FILTER (WHERE o.status = 'delivered')`.

```quiz id=sql2-case-q2 type=truefalse skill=sql2-case
? `COUNT(city)` e `COUNT(*)` restituiscono sempre lo stesso numero.
= false
> `COUNT(city)` ignora le righe in cui `city` è NULL; `COUNT(*)` conta ogni riga.
```

```quiz id=sql2-case-q3 type=fill skill=sql2-case
? Completa per mostrare `0` invece di NULL per i prodotti mai venduti: `___(SUM(oi.quantity), 0)`
= COALESCE
> `COALESCE` restituisce il primo argomento non NULL, quindi una somma NULL diventa 0.
```

```exercise
sql2-ex-order-sizes
```

> [!SUMMARY]
> - `CASE WHEN … THEN … ELSE … END` classifica le righe; vince il primo ramo che corrisponde.
> - NULL è sconosciuto: verificalo con `IS NULL`, sostituiscilo con `COALESCE`, proteggi le divisioni con `NULLIF`.
> - `SUM(CASE WHEN … THEN 1 ELSE 0 END)` conta per condizione dentro un unico `GROUP BY`.
