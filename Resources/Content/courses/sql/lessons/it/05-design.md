## Creare tabelle

`CREATE TABLE` definisce le colonne, i loro tipi e le regole che i dati devono rispettare:

```sql
CREATE TABLE authors (
    id    INTEGER PRIMARY KEY,
    name  TEXT NOT NULL,
    email TEXT UNIQUE
);

CREATE TABLE books (
    id        INTEGER PRIMARY KEY,
    title     TEXT NOT NULL,
    year      INTEGER CHECK (year > 1400),
    author_id INTEGER NOT NULL REFERENCES authors(id)
);

INSERT INTO authors (name, email) VALUES ('Ursula K. Le Guin', 'ursula@example.com');
INSERT INTO books (title, year, author_id) VALUES ('A Wizard of Earthsea', 1968, 1);
SELECT b.title, a.name FROM books AS b JOIN authors AS a ON a.id = b.author_id;
```

## Tipi

SQLite ha poche classi di memorizzazione — `INTEGER`, `REAL`, `TEXT`, `BLOB` e `NULL` — ed è flessibile sui tipi. PostgreSQL e MySQL sono più rigidi e ne offrono molti di più (`VARCHAR(n)`, `NUMERIC(10,2)`, `DATE`, `TIMESTAMP`, `BOOLEAN`, `JSONB`…). Le idee di questa lezione valgono per tutti.

> [!TIP] Soldi
> Nei sistemi reali evita la virgola mobile per i soldi: memorizza i centesimi come interi (`INTEGER`) oppure usa un tipo decimale esatto (`NUMERIC(10,2)` in PostgreSQL).

## Vincoli

I vincoli fanno **rifiutare i dati non validi** al database, qualunque programma li scriva:

| Vincolo | Garantisce |
|------------|-----------|
| `PRIMARY KEY` | Identificatore unico e non nullo per ogni riga |
| `NOT NULL` | Un valore è sempre presente |
| `UNIQUE` | Due righe non hanno mai lo stesso valore |
| `CHECK (condizione)` | Ogni riga soddisfa la condizione |
| `REFERENCES tabella(col)` | Una **chiave esterna**: il valore esiste nell'altra tabella |
| `DEFAULT valore` | Valore usato quando non ne viene dato uno |

Guarda un vincolo al lavoro:

```sql error
CREATE TABLE accounts (id INTEGER PRIMARY KEY, balance INTEGER NOT NULL CHECK (balance >= 0));
INSERT INTO accounts (balance) VALUES (100);
INSERT INTO accounts (balance) VALUES (-5);
```

Il secondo inserimento fallisce con `CHECK constraint failed` — un bug dell'applicazione non può creare un saldo negativo.

## La normalizzazione in un'idea

Memorizza ogni fatto **una sola volta**. Se i dati del cliente fossero ripetuti in ogni ordine, cambiare un'email richiederebbe di aggiornare molte righe — e dimenticarne una crea dati contraddittori. Dividere i dati in tabelle collegate da chiavi (clienti ↔ ordini ↔ righe d'ordine ↔ prodotti) evita il problema. È il cuore della **normalizzazione**.

Una relazione **molti-a-molti** (un ordine ha molti prodotti; un prodotto compare in molti ordini) richiede una **tabella di collegamento** — `order_items` — con una chiave esterna verso ciascun lato e colonne proprie (quantità, prezzo al momento dell'acquisto).

```quiz id=sql-design-q1 type=single skill=sql-design
? Dove va memorizzato il prezzo pagato, in modo che cambiare il prezzo di un prodotto in seguito non cambi i vecchi ordini?
- Solo in `products.price`
+ In `order_items.unit_price`, copiato al momento dell'acquisto
- In `customers`
> I fatti storici appartengono all'evento (la riga d'ordine), non al catalogo attuale.
```

```quiz id=sql-design-q2 type=multiple skill=sql-design
? Quali vincoli rifiuterebbero l'inserimento di un libro con `author_id = 999` quando quell'autore non esiste, o senza titolo? Seleziona tutte le risposte corrette.
+ `REFERENCES authors(id)` su `author_id`
+ `NOT NULL` su `title`
- `UNIQUE` su `title`
> La chiave esterna verifica l'esistenza; NOT NULL richiede un titolo.
```

```quiz id=sql-design-q3 type=truefalse skill=sql-design
? I vincoli servono solo se ogni applicazione si ricorda di controllare le stesse regole.
= false
> I vincoli li fa rispettare il database stesso, per ogni programma che ci scrive.
```

> [!NOTE] Le chiavi esterne in SQLite
> SQLite fa rispettare le chiavi esterne solo con `PRAGMA foreign_keys = ON` — Dev Playground lo attiva per ogni database.

```exercise
sql-ex-create-table
```

> [!SUMMARY]
> - `CREATE TABLE` definisce colonne, tipi e vincoli.
> - I vincoli (PRIMARY KEY, NOT NULL, UNIQUE, CHECK, REFERENCES) rendono impossibili i dati sbagliati.
> - Memorizza ogni fatto una volta sola; collega le tabelle con le chiavi; il molti-a-molti richiede una tabella di collegamento.
