## Lascia che sia il database a far rispettare le regole

Il codice dell'applicazione ha bug; i vincoli non dimenticano. Le regole dichiarate nello schema vengono verificate a **ogni** scrittura, da qualsiasi programma:

```sql
CREATE TABLE accounts (
    id      INTEGER PRIMARY KEY,
    email   TEXT NOT NULL UNIQUE,
    balance INTEGER NOT NULL DEFAULT 0 CHECK (balance >= 0)
);
INSERT INTO accounts (email, balance) VALUES ('ada@example.com', 100);
INSERT OR IGNORE INTO accounts (email) VALUES ('ada@example.com');
UPDATE OR IGNORE accounts SET balance = balance - 500 WHERE id = 1;
SELECT * FROM accounts;
```

L'email duplicata e il saldo negativo sono stati entrambi rifiutati (`OR IGNORE` salta l'istruzione colpevole invece di fallire). Nel codice normale lasceresti emergere l'errore e lo mostreresti all'utente.

## Chiavi esterne e cascate

Una chiave esterna garantisce che un riferimento punti a una riga esistente. `ON DELETE` dice cosa succede ai figli quando il genitore sparisce:

- `RESTRICT` (o il comportamento predefinito) — rifiuta di cancellare un genitore che ha ancora figli;
- `CASCADE` — cancella anche i figli;
- `SET NULL` — mantiene i figli ma azzera il riferimento.

```sql
PRAGMA foreign_keys = ON;
CREATE TABLE posts (id INTEGER PRIMARY KEY, title TEXT NOT NULL);
CREATE TABLE comments (
    id      INTEGER PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    body    TEXT NOT NULL
);
INSERT INTO posts VALUES (1, 'Hello'), (2, 'Window functions');
INSERT INTO comments (post_id, body) VALUES (1, 'First!'), (2, 'Great post'), (2, 'Thanks');
DELETE FROM posts WHERE id = 2;
SELECT post_id, body FROM comments;
```

> [!NOTE] Particolarità di SQLite
> SQLite verifica le chiavi esterne solo dopo `PRAGMA foreign_keys = ON` (Dev Playground lo attiva per te). PostgreSQL e MySQL le fanno sempre rispettare.

## Trigger

Un **trigger** esegue automaticamente del SQL prima o dopo un `INSERT`, `UPDATE` o `DELETE`. Al suo interno, `OLD` è la riga prima della modifica e `NEW` quella dopo. Un uso tipico è un registro di audit:

```sql dataset=shop
CREATE TABLE price_history (
    product_id INTEGER,
    old_price  REAL,
    new_price  REAL
);

CREATE TRIGGER log_price_change
AFTER UPDATE OF price ON products
WHEN OLD.price <> NEW.price
BEGIN
    INSERT INTO price_history VALUES (NEW.id, OLD.price, NEW.price);
END;

UPDATE products SET price = 79.90 WHERE id = 1;
UPDATE products SET price = price WHERE id = 2;
UPDATE products SET price = 12.99 WHERE id = 8;
SELECT p.name, h.old_price, h.new_price
FROM price_history AS h
JOIN products AS p ON p.id = h.product_id;
```

Il secondo aggiornamento non ha cambiato il prezzo, quindi la condizione `WHEN` lo ha saltato.

> [!TIP] Usa i trigger con parsimonia
> I trigger sono invisibili dal codice che esegue l'istruzione. Tienili per regole trasversali come l'audit o i contatori denormalizzati, e documentali.

```quiz id=sql2-int-q1 type=single skill=sql2-integrity
? Cancellare un cliente dovrebbe cancellare anche i suoi ordini. Quale opzione della chiave esterna su `orders.customer_id`?
- `ON DELETE SET NULL`
+ `ON DELETE CASCADE`
- `ON DELETE RESTRICT`
- `ON UPDATE CASCADE`
> CASCADE cancella le righe figlie insieme al genitore.
```

```quiz id=sql2-int-q2 type=truefalse skill=sql2-integrity
? Un vincolo CHECK viene verificato solo quando una riga viene inserita, non quando viene aggiornata.
= false
> I vincoli vengono verificati a ogni inserimento **e** aggiornamento.
```

```quiz id=sql2-int-q3 type=fill skill=sql2-integrity
? Dentro un trigger `AFTER UPDATE`, i valori della riga dopo la modifica sono disponibili come `___.colonna`.
= NEW
> `NEW` contiene i valori aggiornati, `OLD` quelli precedenti.
```

```exercise
sql2-ex-audit
```

> [!SUMMARY]
> - `NOT NULL`, `UNIQUE`, `CHECK` e le chiavi esterne vengono fatti rispettare a ogni scrittura.
> - `ON DELETE CASCADE / SET NULL / RESTRICT` decidono cosa succede ai figli.
> - I trigger eseguono SQL in automatico; `OLD` e `NEW` danno la riga prima e dopo.
