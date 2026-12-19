## EXISTS: ce n'è almeno uno?

`EXISTS (subquery)` è vero quando la subquery restituisce almeno una riga. Di solito è **correlata**: la subquery fa riferimento alla riga esterna.

```sql dataset=shop
SELECT c.name
FROM customers AS c
WHERE EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.id AND o.status = 'pending'
)
ORDER BY c.name;
```

Il `SELECT 1` non conta: `EXISTS` verifica solo se una riga esiste, e si ferma alla prima.

## Anti-join: ciò che manca

«I clienti che non hanno mai ordinato», «i prodotti mai venduti»: sono **anti-join**. `NOT EXISTS` li esprime direttamente; `LEFT JOIN … WHERE right.id IS NULL` è uno schema equivalente:

```sql dataset=shop
SELECT c.name
FROM customers AS c
WHERE NOT EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
ORDER BY c.name;

SELECT p.name
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
WHERE oi.product_id IS NULL
ORDER BY p.name;
```

> [!MISTAKE] NOT IN e NULL
> `WHERE id NOT IN (SELECT customer_id FROM …)` non restituisce **nessuna riga** se la subquery contiene anche un solo NULL, perché `x NOT IN (…, NULL)` è sconosciuto. `NOT EXISTS` non ha questa trappola.

```sql
CREATE TABLE a (x INTEGER);
CREATE TABLE b (x INTEGER);
INSERT INTO a VALUES (1), (2), (3);
INSERT INTO b VALUES (1), (NULL);
SELECT 'NOT IN' AS method, COUNT(*) AS rows FROM a WHERE x NOT IN (SELECT x FROM b)
UNION ALL
SELECT 'NOT EXISTS', COUNT(*) FROM a WHERE NOT EXISTS (SELECT 1 FROM b WHERE b.x = a.x);
```

## Operazioni sugli insiemi

`UNION`, `INTERSECT` ed `EXCEPT` combinano i risultati di due query con le stesse colonne:

- `UNION` — righe presenti in una delle due (duplicati tolti; `UNION ALL` li mantiene);
- `INTERSECT` — righe presenti in entrambe;
- `EXCEPT` — righe presenti nella prima ma non nella seconda.

```sql dataset=shop
-- Cities with customers who bought books, but none who bought electronics
SELECT c.city FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE p.category = 'Books'
EXCEPT
SELECT c.city FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE p.category = 'Electronics';
```

```quiz id=sql2-ex-q1 type=single skill=sql2-exists
? Quale query trova i prodotti che non compaiono in nessun ordine?
- `SELECT name FROM products WHERE id IN (SELECT product_id FROM order_items)`
+ `SELECT name FROM products AS p WHERE NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id)`
- `SELECT name FROM products JOIN order_items ON order_items.product_id = products.id`
- `SELECT name FROM products WHERE EXISTS (SELECT 1 FROM order_items)`
> NOT EXISTS con una condizione correlata tiene esattamente i prodotti senza righe d'ordine corrispondenti.
```

```quiz id=sql2-ex-q2 type=truefalse skill=sql2-exists
? `UNION` mantiene le righe duplicate.
= false
> `UNION` toglie i duplicati; usa `UNION ALL` per mantenerli (ed è anche più veloce).
```

```quiz id=sql2-ex-q3 type=single skill=sql2-exists
? Le righe della query A che non sono nella query B:
- `A UNION B`
- `A INTERSECT B`
+ `A EXCEPT B`
- `A JOIN B`
> `EXCEPT` sottrae il secondo risultato dal primo.
```

```exercise
sql2-ex-loyal-customers
```

> [!SUMMARY]
> - `EXISTS` / `NOT EXISTS` con una subquery correlata rispondono alle domande «ce n'è qualcuno…?».
> - Gli anti-join trovano ciò che manca; preferisci `NOT EXISTS` a `NOT IN` (trappola del NULL).
> - `UNION`, `INTERSECT`, `EXCEPT` combinano insiemi di risultati con le stesse colonne.
