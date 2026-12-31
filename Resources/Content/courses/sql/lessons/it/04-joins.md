## Perché i dati stanno in più tabelle

Un ordine appartiene a un cliente. Invece di copiare nome ed email del cliente in ogni ordine (e doverli aggiornare tutti quando cambia l'email), `orders.customer_id` memorizza l'**id** del cliente. Per rispondere a «chi ha fatto l'ordine 4?» **unisci** (join) le tabelle su quella relazione.

## INNER JOIN

```sql dataset=shop
SELECT o.id AS order_id, o.ordered_on, c.name
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
ORDER BY o.id;
```

- `JOIN` (abbreviazione di `INNER JOIN`) abbina ogni ordine al cliente con l'`id` corrispondente.
- `ON` esprime la condizione di corrispondenza.
- Gli **alias** delle tabelle (`o`, `c`) tengono i riferimenti alle colonne brevi e non ambigui — entrambe le tabelle hanno una colonna `id`.

Un inner join tiene solo le righe con una corrispondenza da entrambe le parti.

## LEFT JOIN

`LEFT JOIN` tiene **ogni** riga della tabella di sinistra, riempiendo con NULL la parte destra quando non c'è corrispondenza. Questo lo rende lo strumento per le domande «quali X non hanno Y?»:

```sql dataset=shop
SELECT c.name, COUNT(o.id) AS orders
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id, c.name
ORDER BY orders DESC, c.name;
```

`COUNT(o.id)` conta solo gli ordini abbinati, quindi i clienti senza ordini mostrano 0. Aggiungere `WHERE o.id IS NULL` (senza raggruppare) elenca esattamente i clienti che non hanno mai ordinato.

## Unire più tabelle

Le righe d'ordine collegano ordini e prodotti. Concatenare i join risponde a domande più ricche — che cosa ha comprato ogni cliente?

```sql dataset=shop
SELECT c.name AS customer, p.name AS product, oi.quantity
FROM order_items AS oi
JOIN orders    AS o ON o.id = oi.order_id
JOIN customers AS c ON c.id = o.customer_id
JOIN products  AS p ON p.id = oi.product_id
WHERE o.status <> 'cancelled'
ORDER BY c.name, p.name;
```

Insieme al raggruppamento, i join producono report:

```sql dataset=shop
SELECT p.category, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
GROUP BY p.category
ORDER BY revenue DESC;
```

> [!MISTAKE] Dimenticare la condizione ON
> Un join senza un `ON` corretto (o un `CROSS JOIN`) abbina ogni riga con ogni altra: 10 clienti × 12 ordini = 120 righe senza senso. Se un risultato è sospettosamente grande, controlla le condizioni di join.

```quiz id=sql-join-q1 type=single skill=sql-join
? Quale join elenca tutti i prodotti, compresi quelli mai ordinati?
- `products JOIN order_items ON …`
+ `products LEFT JOIN order_items ON …`
- `order_items LEFT JOIN products ON …`
> La tabella le cui righe devono comparire tutte va a sinistra di un LEFT JOIN.
```

```quiz id=sql-join-q2 type=single skill=sql-join
? Dopo `customers LEFT JOIN orders`, quanto vale `orders.id` per un cliente senza ordini?
+ `NULL`
- `0`
- L'id del cliente
- La riga viene rimossa
> Le colonne della parte destra senza corrispondenza valgono NULL.
```

```quiz id=sql-join-q3 type=multiple skill=sql-join
? Perché usare alias di tabella come `c` e `o`? Seleziona tutte le risposte corrette.
+ Riferimenti alle colonne più brevi
+ Tolgono l'ambiguità tra colonne con lo stesso nome, come `id`
- Fanno eseguire la query in parallelo
> Gli alias servono a leggibilità e assenza di ambiguità.
```

```exercise
sql-ex-join
```

```exercise
sql-ex-no-orders
```

> [!SUMMARY]
> - Le tabelle collegate si riferiscono l'una all'altra tramite chiavi; `JOIN … ON` le combina.
> - `INNER JOIN` tiene le corrispondenze; `LEFT JOIN` tiene ogni riga di sinistra (NULL quando manca la corrispondenza).
> - Concatena i join per le domande su più tabelle; controlla sempre le condizioni `ON`.
