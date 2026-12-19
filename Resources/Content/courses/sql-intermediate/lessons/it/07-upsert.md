## Viste: query salvate

Una **vista** dà un nome a una query. Poi la interroghi come una tabella, e riflette sempre i dati attuali — non viene copiato nulla:

```sql dataset=shop
CREATE VIEW order_totals AS
SELECT o.id, o.customer_id, o.status, ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.id;

SELECT status, COUNT(*) AS orders, ROUND(SUM(total), 2) AS revenue
FROM order_totals
GROUP BY status
ORDER BY revenue DESC;

UPDATE order_items SET quantity = 3 WHERE order_id = 12;
SELECT id, total FROM order_totals WHERE id = 12;
```

Le viste tengono la logica complessa in un solo posto: ogni report che ha bisogno dei totali degli ordini usa la stessa definizione.

## Upsert: inserire o aggiornare

Importare dati spesso significa «inserisci questa riga, o aggiornala se esiste già». `INSERT … ON CONFLICT … DO UPDATE` (un **upsert**) lo fa in una sola istruzione. Dentro `DO UPDATE`, `excluded` si riferisce alla riga che hai provato a inserire:

```sql dataset=shop
INSERT INTO products (id, name, category, price, stock) VALUES
    (11, 'Coffee mug', 'Home', 9.90, 30),
    (15, 'Cable organiser', 'Home', 12.00, 40)
ON CONFLICT (id) DO UPDATE SET stock = stock + excluded.stock;

SELECT id, name, stock FROM products WHERE id IN (11, 15);
```

Il prodotto 11 esisteva, quindi la sua giacenza è aumentata di 30; il prodotto 15 era nuovo, quindi è stato inserito. `ON CONFLICT DO NOTHING` salta semplicemente le righe che andrebbero in conflitto.

## RETURNING

`RETURNING` fa restituire a `INSERT`, `UPDATE` e `DELETE` le righe toccate — non serve una seconda query per conoscere gli id generati o i nuovi valori:

```sql dataset=shop
UPDATE products
SET price = ROUND(price * 0.9, 2)
WHERE category = 'Books'
RETURNING id, name, price AS discounted_price;
```

```sql dataset=shop
DELETE FROM orders
WHERE status = 'cancelled'
  AND NOT EXISTS (SELECT 1 FROM order_items WHERE order_id = orders.id)
RETURNING id;

INSERT INTO customers (name, email, city, joined_on)
VALUES ('Hedy Lamarr', 'hedy@example.com', 'Vienna', '2025-11-02')
RETURNING id, name;
```

L'ordine annullato ha ancora articoli, quindi non viene cancellato nulla (un risultato vuoto), mentre il nuovo cliente riceve l'id 11.

```quiz id=sql2-ups-q1 type=single skill=sql2-modify
? In `ON CONFLICT (sku) DO UPDATE SET qty = qty + excluded.qty`, che cos'è `excluded.qty`?
- La quantità memorizzata prima dell'istruzione
+ La quantità nella riga che hai provato a inserire
- La quantità della riga che è stata cancellata
- Sempre NULL
> `excluded` è la riga proposta; il nome della colonna da solo si riferisce alla riga esistente.
```

```quiz id=sql2-ups-q2 type=truefalse skill=sql2-modify
? Una vista memorizza una copia delle righe nel momento in cui viene creata.
= false
> Una vista memorizza solo la query. Ogni SELECT la esegue di nuovo sui dati attuali.
```

```quiz id=sql2-ups-q3 type=fill skill=sql2-modify
? Completa per riavere gli id delle righe cancellate: `DELETE FROM sessions WHERE expired = 1 ___ id;`
= RETURNING
> `RETURNING` elenca le colonne di ogni riga toccata.
```

```exercise
sql2-ex-restock
```

> [!SUMMARY]
> - `CREATE VIEW nome AS SELECT …` salva una query; mostra sempre i dati attuali.
> - `INSERT … ON CONFLICT (chiave) DO UPDATE SET col = … excluded.col …` inserisce o aggiorna.
> - `RETURNING` restituisce le righe modificate da `INSERT`, `UPDATE` o `DELETE`.
