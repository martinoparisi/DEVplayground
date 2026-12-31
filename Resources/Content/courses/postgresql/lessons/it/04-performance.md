## Indici

Senza un indice, trovare le righe significa leggere tutta la tabella (una **scansione sequenziale**). Un indice è una struttura ordinata che permette a PostgreSQL di saltare alle righe corrispondenti. L'indice predefinito **B-tree** supporta `=`, `<`, `>`, `BETWEEN`, `ORDER BY` e `LIKE 'abc%'` con prefisso; gli indici **GIN** supportano il contenimento JSONB, gli array e la ricerca full-text.

```postgresql norun
CREATE INDEX orders_customer_idx ON orders (customer_id);                 -- foreign keys are not indexed automatically
CREATE INDEX orders_status_date_idx ON orders (status, ordered_on DESC);   -- multi-column: order matters
CREATE INDEX gadgets_specs_idx ON gadgets USING gin (specs);               -- for @> queries
CREATE UNIQUE INDEX users_email_idx ON users (lower(email));               -- expression index: case-insensitive uniqueness
```

Gli indici velocizzano le letture ma rallentano le scritture e occupano spazio: aggiungili per schemi di query reali, non «per sicurezza».

## EXPLAIN

`EXPLAIN` mostra il piano scelto da PostgreSQL; `EXPLAIN ANALYZE` esegue la query e aggiunge tempi e conteggi di righe reali:

```text norun
EXPLAIN ANALYZE SELECT * FROM orders WHERE customer_id = 42;

Index Scan using orders_customer_idx on orders  (cost=0.29..8.31 rows=1 width=40) (actual time=0.021..0.023 rows=3 loops=1)
  Index Cond: (customer_id = 42)
Planning Time: 0.110 ms
Execution Time: 0.045 ms
```

Cerca `Seq Scan` su tabelle grandi combinato con un `WHERE` selettivo, e stime di `rows` molto lontane da quelle reali (esegui `ANALYZE` per aggiornare le statistiche). Tabelle minuscole come il dataset di esempio vengono sempre scansionate in modo sequenziale — per loro è il piano più veloce.

## Transazioni

Una transazione raggruppa istruzioni che riescono o falliscono insieme. Tutto ciò che sta tra `BEGIN` e `COMMIT` è invisibile alle altre sessioni finché non viene confermato, e `ROLLBACK` lo annulla:

```postgresql
CREATE TABLE wallets (owner text PRIMARY KEY, balance numeric(10,2) NOT NULL CHECK (balance >= 0));
INSERT INTO wallets VALUES ('ada', 100), ('bob', 20);

BEGIN;
UPDATE wallets SET balance = balance - 30 WHERE owner = 'ada';
UPDATE wallets SET balance = balance + 30 WHERE owner = 'bob';
COMMIT;

BEGIN;
UPDATE wallets SET balance = 0 WHERE owner = 'ada';             -- a change we decide not to keep
ROLLBACK;                                                      -- undone: ada still has 70

SELECT * FROM wallets ORDER BY owner;
```

Se un'istruzione dentro una transazione **fallisce** — per esempio un trasferimento che renderebbe negativo un saldo e violerebbe il CHECK — PostgreSQL interrompe la transazione: ogni istruzione successiva viene rifiutata fino al `ROLLBACK`, e nessuna delle sue modifiche viene conservata. Qui gli script si fermano al primo errore, quindi prova da solo il caso che fallisce nel playground SQL con il motore PostgreSQL.

## Upsert

`INSERT … ON CONFLICT` inserisce una riga, oppure aggiorna quella esistente quando verrebbe violato un vincolo di unicità — in modo atomico, senza race condition:

```postgresql
CREATE TABLE stock (sku text PRIMARY KEY, quantity int NOT NULL);
INSERT INTO stock VALUES ('mug', 5);

INSERT INTO stock (sku, quantity) VALUES ('mug', 3), ('pen', 10)
ON CONFLICT (sku) DO UPDATE SET quantity = stock.quantity + EXCLUDED.quantity;

SELECT * FROM stock ORDER BY sku;
```

`EXCLUDED` si riferisce alla riga che hai provato a inserire. `ON CONFLICT DO NOTHING` salta semplicemente i duplicati.

```quiz id=pg-perf-q1 type=single skill=pg-performance
? Le query filtrano su `orders.customer_id`, una colonna chiave esterna. Che cosa dovresti aggiungere?
+ Un indice su `orders (customer_id)`
- Niente: le chiavi esterne vengono indicizzate automaticamente
- Un indice GIN sull'intera tabella
- Un vincolo CHECK
> PostgreSQL indicizza le chiavi primarie e i vincoli di unicità, ma non il lato che fa riferimento nelle chiavi esterne.
```

```quiz id=pg-perf-q2 type=single skill=pg-performance
? Dopo queste istruzioni, che cosa restituisce `SELECT hits FROM visits WHERE page = 'home'`?
~~~
CREATE TABLE visits (page text PRIMARY KEY, hits int NOT NULL);
INSERT INTO visits VALUES ('home', 1) ON CONFLICT (page) DO UPDATE SET hits = visits.hits + 1;
INSERT INTO visits VALUES ('home', 1) ON CONFLICT (page) DO UPDATE SET hits = visits.hits + 1;
INSERT INTO visits VALUES ('home', 1) ON CONFLICT (page) DO NOTHING;
~~~
+ 2
- 1
- 3
- Un errore: chiave duplicata
> Il primo inserimento crea la riga, il secondo va in conflitto e la incrementa, il terzo viene saltato.
```

```exercise
pg-ex-upsert
```

> [!SUMMARY]
> - Indici B-tree per uguaglianza/intervalli/ordinamento, GIN per JSONB e array; indicizza le chiavi esterne su cui filtri.
> - `EXPLAIN ANALYZE` mostra il piano reale e i tempi.
> - Le transazioni rendono atomiche le modifiche in più passi; `ON CONFLICT` implementa upsert sicuri.
