## InnoDB: transazioni e chiavi esterne

MySQL supporta diversi motori di archiviazione; **InnoDB** (quello predefinito) fornisce transazioni, lock a livello di riga, recupero dopo i crash e chiavi esterne. Usalo per tutto, a meno che tu non abbia un motivo molto specifico per non farlo.

```mysql
CREATE TABLE authors (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL);
CREATE TABLE books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    author_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    FOREIGN KEY (author_id) REFERENCES authors(id) ON DELETE CASCADE
);
INSERT INTO authors (name) VALUES ('Austen'), ('Herbert');
INSERT INTO books (author_id, title) VALUES (1, 'Emma'), (1, 'Persuasion'), (2, 'Dune');

START TRANSACTION;
DELETE FROM authors WHERE name = 'Austen';      -- cascades to her books
SELECT COUNT(*) AS books_left FROM books;
ROLLBACK;                                       -- changed our mind: everything is back

SELECT a.name, COUNT(b.id) AS books FROM authors a LEFT JOIN books b ON b.author_id = a.id GROUP BY a.id, a.name ORDER BY a.name;
```

`ON DELETE CASCADE` cancella automaticamente le righe figlie; il comportamento predefinito (`RESTRICT`) rifiuta di cancellare un genitore che ha ancora figli.

## Indici ed EXPLAIN

MySQL indicizza automaticamente le chiavi primarie, le colonne uniche e le chiavi esterne. Aggiungine altri per le colonne su cui le tue query filtrano, fanno join e ordinano:

```mysql
CREATE TABLE events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    kind VARCHAR(20) NOT NULL,
    created_at DATETIME NOT NULL,
    INDEX events_user_time (user_id, created_at)
);
INSERT INTO events (user_id, kind, created_at) VALUES (1, 'login', '2026-01-01 09:00'), (2, 'login', '2026-01-01 10:00'), (1, 'logout', '2026-01-01 11:00');
EXPLAIN SELECT kind FROM events WHERE user_id = 1 ORDER BY created_at;
```

Nell'output di `EXPLAIN`, `key` mostra l'indice scelto e `type` come vengono trovate le righe (`ref`/`range` bene, `ALL` = scansione completa della tabella). Un indice composto `(user_id, created_at)` serve «filtra per utente, ordina per tempo» con un'unica struttura — l'ordine delle colonne conta.

## Utenti e privilegi

Le applicazioni dovrebbero collegarsi con un account dedicato che abbia solo i privilegi necessari:

```mysql norun
CREATE USER 'shop_app'@'%' IDENTIFIED BY 'a-long-random-password';
GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO 'shop_app'@'%';
-- no DROP, no GRANT, no access to other databases
```

(Qui il tuo codice stesso gira come un utente limitato di questo tipo: può usare solo il proprio database temporaneo.) I backup si fanno con `mysqldump shop > shop.sql` o con strumenti di backup fisico, e si ripristinano rieseguendo il SQL.

```quiz id=my-innodb-q1 type=single skill=my-innodb
? Viene cancellata una riga genitore con dei figli, e la chiave esterna non ha una clausola ON DELETE. Che cosa succede?
+ La cancellazione fallisce perché il comportamento predefinito è RESTRICT
- Vengono cancellati anche i figli
- La chiave esterna dei figli diventa NULL
- La cancellazione riesce e lascia degli orfani
> Senza CASCADE o SET NULL, InnoDB protegge l'integrità referenziale rifiutando la cancellazione.
```

```quiz id=my-innodb-q2 type=single skill=my-innodb
? Nell'output di EXPLAIN, `type: ALL` su una tabella grande di solito significa…
+ Una scansione completa della tabella: valuta un indice sulle colonne del WHERE/JOIN
- La query usa ogni indice
- Il risultato contiene tutte le righe
- La query era in cache
> ALL legge ogni riga; ref/range/const usano gli indici.
```

```exercise
my-ex-transfer
```

> [!SUMMARY]
> - InnoDB dà transazioni (`START TRANSACTION`/`COMMIT`/`ROLLBACK`) e chiavi esterne con opzioni di cascata.
> - Gli indici composti servono filtri e ordinamenti combinati; leggi `EXPLAIN` (`key`, `type`).
> - Le applicazioni usano account con il minimo dei privilegi.
