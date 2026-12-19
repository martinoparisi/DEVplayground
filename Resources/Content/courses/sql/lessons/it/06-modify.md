## INSERT

```sql dataset=shop
INSERT INTO products (name, category, price, stock)
VALUES ('Mouse pad', 'Electronics', 12.00, 80),
       ('Pencil set', 'Stationery', 7.50, 40);

SELECT id, name, price FROM products ORDER BY id DESC LIMIT 2;
```

Elenca esplicitamente le colonne: l'istruzione continua a funzionare se in seguito si aggiungono colonne, e quelle omesse ricevono il loro `DEFAULT` (o NULL). Una `INTEGER PRIMARY KEY` viene assegnata automaticamente.

## UPDATE

`UPDATE` modifica righe esistenti — **tutte le righe trovate dal WHERE**:

```sql dataset=shop
UPDATE products
SET price = ROUND(price * 0.9, 2)
WHERE category = 'Books';

SELECT name, price FROM products WHERE category = 'Books';
```

> [!WARNING] UPDATE e DELETE senza WHERE
> `UPDATE products SET price = 0;` cambia **ogni** prodotto. `DELETE FROM orders;` svuota la tabella. Prima di eseguire una modifica, esegui lo stesso `WHERE` in una `SELECT` per vedere quali righe verranno toccate.

## DELETE

```sql dataset=shop
DELETE FROM order_items WHERE order_id = 6;
DELETE FROM orders WHERE id = 6;
SELECT COUNT(*) AS orders_left FROM orders;
```

L'ordine conta: l'ordine 6 ha righe d'ordine che lo riferiscono, quindi le righe vengono cancellate per prime. Cancellare prima l'ordine violerebbe la chiave esterna da `order_items.order_id`.

## Transazioni

Una **transazione** raggruppa istruzioni che riescono o falliscono **insieme**. Se qualcosa va storto prima del `COMMIT`, `ROLLBACK` annulla tutto — indispensabile per operazioni come spostare scorte o denaro:

```sql dataset=shop
BEGIN;
UPDATE products SET stock = stock - 1 WHERE id = 3;
INSERT INTO orders (customer_id, ordered_on, status) VALUES (2, '2025-11-01', 'pending');
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (last_insert_rowid(), 3, 1, 249.00);
COMMIT;

SELECT stock FROM products WHERE id = 3;
```

I database garantiscono per le transazioni le proprietà **ACID**: Atomicità (tutto o niente), Consistenza (i vincoli restano validi), Isolamento (le transazioni concorrenti non vedono il lavoro a metà delle altre) e Durabilità (i dati confermati sopravvivono ai crash).

```quiz id=sql-mod-q1 type=single skill=sql-modify
? Che cosa fa `DELETE FROM customers;`?
- Cancella la struttura della tabella
+ Cancella ogni riga ma mantiene la tabella
- Niente, senza un WHERE
> DELETE rimuove le righe; `DROP TABLE` rimuove la tabella stessa.
```

```quiz id=sql-mod-q2 type=single skill=sql-modify
? A metà di una transazione un INSERT viola un vincolo. Che cosa deve succedere?
+ ROLLBACK, così non resta nessuna modifica della transazione
- COMMIT delle istruzioni che hanno funzionato
- Niente, il database sistemerà da solo
> Atomicità: o avviene tutto il gruppo di modifiche, o niente.
```

```quiz id=sql-mod-q3 type=multiple skill=sql-modify
? Abitudini sicure prima di eseguire un UPDATE in produzione? Seleziona tutte le risposte corrette.
+ Eseguire prima la condizione WHERE in una SELECT
+ Racchiudere le modifiche collegate in una transazione
- Togliere la clausola WHERE per essere sicuri di aggiornare tutto
+ Avere un backup
> Controlla la portata, raggruppa le modifiche e tieniti una via di ritorno.
```

```exercise
sql-ex-update
```

> [!SUMMARY]
> - `INSERT INTO t (colonne) VALUES (…)`; elenca le colonne esplicitamente.
> - `UPDATE … SET … WHERE …` e `DELETE FROM … WHERE …` toccano ogni riga trovata — controlla prima il WHERE.
> - Le transazioni (`BEGIN` … `COMMIT`/`ROLLBACK`) rendono atomici i gruppi di modifiche.
