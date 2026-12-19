## Subquery

Una **subquery** è una query dentro un'altra query. Nel `WHERE` può produrre un valore o una lista con cui confrontare:

```sql dataset=shop
SELECT name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;
```

```sql dataset=shop
SELECT name
FROM customers
WHERE id IN (SELECT customer_id FROM orders WHERE status = 'pending');
```

`EXISTS` verifica se una subquery correlata restituisce almeno una riga — spesso più chiaro di un join per le domande sì/no:

```sql dataset=shop
SELECT p.name
FROM products AS p
WHERE NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id);
```

## Common table expression (WITH)

Una **CTE** dà un nome a un risultato intermedio, trasformando una query annidata in passi leggibili:

```sql dataset=shop
WITH customer_spend AS (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS spent
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT c.name, ROUND(cs.spent, 2) AS spent
FROM customer_spend AS cs
JOIN customers AS c ON c.id = cs.customer_id
WHERE cs.spent > (SELECT AVG(spent) FROM customer_spend)
ORDER BY cs.spent DESC;
```

Leggila dall'alto in basso: prima calcola la spesa di ogni cliente, poi tieni quelli sopra la media.

## Indici

Trovare righe con una condizione di solito richiede di scorrere tutta la tabella. Un **indice** è una struttura ordinata (un B-tree) su una o più colonne che permette al database di saltare direttamente alle righe corrispondenti — come l'indice analitico in fondo a un libro.

```sql dataset=shop
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 1;
CREATE INDEX idx_orders_customer ON orders(customer_id);
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 1;
```

Il piano passa da `SCAN orders` a `SEARCH orders USING INDEX`. Le chiavi primarie e le colonne `UNIQUE` sono indicizzate automaticamente.

Gli indici non sono gratis: occupano spazio e ogni `INSERT`, `UPDATE` e `DELETE` deve aggiornarli. Aggiungili sulle colonne che filtri, unisci o ordini spesso — le chiavi esterne sono candidate tipiche — non su ogni colonna.

```quiz id=sql-sub-q1 type=single skill=sql-advanced
? Quale query trova i prodotti più cari della media?
+ `SELECT name FROM products WHERE price > (SELECT AVG(price) FROM products);`
- `SELECT name FROM products WHERE price > AVG(price);`
- `SELECT name FROM products HAVING price > AVG(price);`
> Un'aggregazione sull'intera tabella usata in un filtro di riga ha bisogno della sua (sub)query.
```

```quiz id=sql-sub-q2 type=multiple skill=sql-advanced
? Quali sono i costi di un indice? Seleziona tutte le risposte corrette.
+ Spazio in più
+ Inserimenti e aggiornamenti più lenti
- Ricerche più lente sulla colonna indicizzata
> Le ricerche diventano più veloci; le scritture pagano il costo di manutenzione.
```

```quiz id=sql-sub-q3 type=truefalse skill=sql-advanced
? Una CTE (`WITH name AS (...)`) può essere riferita più di una volta nella query principale.
= true
> È uno dei suoi vantaggi rispetto a ripetere una subquery.
```

```exercise
sql-ex-above-average
```

> [!SUMMARY]
> - Le subquery restituiscono valori o liste per il `WHERE`; `EXISTS` verifica l'esistenza di righe collegate.
> - `WITH` dà un nome ai risultati intermedi e rende leggibili le query complesse.
> - Gli indici velocizzano ricerche, join e ordinamenti sulle loro colonne, al costo di spazio e scritture più lente.
