## Il cavallo da lavoro del web

MySQL fa girare una parte enorme del web: WordPress, Drupal, molti prodotti SaaS e grandi servizi. Il SQL standard funziona come l'hai imparato; MySQL aggiunge tipi, funzioni e convenzioni propri — e alcune differenze che vale la pena conoscere.

> [!NOTE] Eseguire MySQL qui
> Gli esempi girano su un vero server MySQL 8.4 in un container Docker (attivalo in **Impostazioni › Runtime**). Ogni esecuzione usa un database nuovo che viene cancellato alla fine. Il playground SQL può passare il suo motore a MySQL per esperimenti persistenti.

## Creare tabelle

```mysql
CREATE TABLE members (
    id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email      VARCHAR(255) NOT NULL UNIQUE,
    name       VARCHAR(100) NOT NULL,
    plan       ENUM('free', 'pro', 'team') NOT NULL DEFAULT 'free',
    credits    DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    joined_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;

INSERT INTO members (email, name, plan, credits) VALUES
    ('ada@example.com', 'Ada', 'pro', 12.50),
    ('linus@example.com', 'Linus', DEFAULT, 0);
SELECT LAST_INSERT_ID() AS first_id_of_last_insert;

SELECT id, name, plan, credits FROM members ORDER BY id;
```

- `AUTO_INCREMENT` genera gli id; `LAST_INSERT_ID()` restituisce il primo id dell'ultimo inserimento nella tua sessione.
- `VARCHAR(n)` è il tipo di testo abituale per le colonne indicizzate; `TEXT` non si può indicizzare per intero senza una lunghezza di prefisso.
- `ENUM` limita una colonna a un elenco fisso di stringhe (comodo, ma cambiare l'elenco richiede `ALTER TABLE`).
- Gli interi `UNSIGNED` non possono essere negativi e raddoppiano l'intervallo positivo.

## Esaminare lo schema

```mysql
CREATE TABLE notes (id INT AUTO_INCREMENT PRIMARY KEY, body TEXT NOT NULL, pinned BOOLEAN NOT NULL DEFAULT FALSE);
SHOW TABLES;
DESCRIBE notes;
```

`BOOLEAN` è un alias di `TINYINT(1)`: `TRUE` vale 1 e `FALSE` vale 0.

> [!MISTAKE] Stringhe tra virgolette doppie
> In MySQL, `"testo"` è per default una stringa letterale, ma nel SQL standard (e in PostgreSQL) le virgolette doppie indicano identificatori. Usa gli apici singoli per le stringhe e i backtick (`` `order` ``) per gli identificatori che coincidono con parole chiave.

```quiz id=my-basics-q1 type=single skill=my-basics
? Quale definizione di colonna dà id che aumentano automaticamente?
+ `id INT AUTO_INCREMENT PRIMARY KEY`
- `id INT SERIAL`
- `id INT GENERATED ALWAYS AS IDENTITY` (l'unica sintassi di MySQL)
- `id INT DEFAULT NEXT`
> AUTO_INCREMENT è il meccanismo di MySQL.
```

```quiz id=my-basics-q2 type=truefalse skill=my-basics
? `ENUM('free', 'pro')` rifiuta (in modalità strict) l'inserimento del valore 'gold'.
= true
> La modalità SQL strict predefinita di MySQL 8 dà un errore per i valori ENUM non validi.
```

```exercise
my-ex-members
```

> [!SUMMARY]
> - Chiavi `AUTO_INCREMENT`, `VARCHAR` per il testo indicizzato, `DECIMAL` per i soldi, `DATETIME`/`TIMESTAMP` per il tempo.
> - `ENUM` per piccoli insiemi fissi; `BOOLEAN` è `TINYINT(1)`.
> - `SHOW TABLES` e `DESCRIBE t` esaminano lo schema; apici singoli per le stringhe, backtick per gli identificatori.
