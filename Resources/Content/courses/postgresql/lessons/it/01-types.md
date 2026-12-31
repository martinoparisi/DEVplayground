## Il database preferito da chi sviluppa

PostgreSQL è un database relazionale libero e open source, noto per la correttezza, il rispetto degli standard e l'estensibilità. Tutto ciò che hai visto nel corso di SQL vale anche qui; PostgreSQL aggiunge un sistema di tipi più ricco e funzionalità potenti che incontrerai in questo corso.

> [!NOTE] Eseguire PostgreSQL qui
> Gli esempi girano su un vero server PostgreSQL 16 in un container Docker. Attiva Docker e scarica l'immagine una volta in **Impostazioni › Runtime**; ogni esecuzione riceve un database nuovo e vuoto che viene cancellato alla fine. Anche il playground SQL può passare il suo motore a PostgreSQL per esperimenti persistenti.

## Scegliere i tipi

| Esigenza | Tipo | Note |
|------|------|-------|
| numeri interi | `integer`, `bigint` | `bigint` per id e contatori che possono crescere |
| soldi, decimali esatti | `numeric(10,2)` | mai `real`/`double` per i soldi |
| testo | `text` | nessuna differenza di prestazioni rispetto a `varchar(n)`; aggiungi un CHECK se ti serve un limite |
| vero/falso | `boolean` | |
| date e orari | `date`, `timestamptz` | `timestamptz` memorizza un istante assoluto — usalo per gli eventi |
| identificatori dall'esterno | `uuid` | `gen_random_uuid()` ne genera uno |

```postgresql
CREATE TABLE events (
    id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title      text NOT NULL CHECK (length(title) BETWEEN 3 AND 100),
    price      numeric(8,2) NOT NULL DEFAULT 0 CHECK (price >= 0),
    starts_at  timestamptz NOT NULL,
    published  boolean NOT NULL DEFAULT false
);

INSERT INTO events (title, price, starts_at) VALUES
    ('Intro to SQL', 0, '2026-12-01 18:00+01'),
    ('Advanced Postgres', 49.90, '2026-12-08 18:00+01');

SELECT id, title, price, starts_at::date AS day, published FROM events ORDER BY starts_at;
```

- `GENERATED ALWAYS AS IDENTITY` è l'auto-incremento dello standard SQL (il codice più vecchio usa `serial`).
- `::date` è l'operatore di conversione di PostgreSQL (in SQL standard: `CAST(x AS date)`).
- I vincoli CHECK rifiutano le righe non valide a livello di database — l'ultima linea di difesa per la qualità dei dati.

## I vincoli al lavoro

```postgresql error
CREATE TABLE accounts (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email text NOT NULL UNIQUE,
    balance numeric(12,2) NOT NULL CHECK (balance >= 0)
);
INSERT INTO accounts (email, balance) VALUES ('ada@example.com', 100);
INSERT INTO accounts (email, balance) VALUES ('ada@example.com', 50);
```

Il secondo inserimento fallisce con una **violazione di unicità**: il database garantisce ciò che il codice dell'applicazione potrebbe dimenticare.

## Funzioni utili

```postgresql dataset=shop
SELECT name,
       upper(left(name, 3))                     AS code,
       price,
       round(price * 1.22, 2)                   AS with_vat,
       ordered.last_order
FROM products
LEFT JOIN LATERAL (
    SELECT max(o.ordered_on) AS last_order
    FROM order_items oi JOIN orders o ON o.id = oi.order_id
    WHERE oi.product_id = products.id
) AS ordered ON true
WHERE category = 'Books'
ORDER BY price DESC;
```

(`LATERAL` permette a una subquery di riferirsi alle colonne della riga in elaborazione — comodo per «l'ultimo X per ogni riga».)

```quiz id=pg-types-q1 type=single skill=pg-types
? Quale tipo dovrebbe memorizzare i prezzi dei prodotti?
+ `numeric(10,2)`
- `real`
- `double precision`
- `text`
> I tipi in virgola mobile non possono rappresentare esattamente la maggior parte delle frazioni decimali.
```

```quiz id=pg-types-q2 type=truefalse skill=pg-types
? Un vincolo CHECK viene fatto rispettare dal database a ogni INSERT e UPDATE, indipendentemente da quale applicazione scrive i dati.
= true
> I vincoli proteggono i dati anche quando il codice dell'applicazione ha dei bug.
```

```exercise
pg-ex-schema
```

> [!SUMMARY]
> - Scegli tipi precisi: `numeric` per i soldi, `timestamptz` per gli eventi, chiavi `bigint` identity.
> - I vincoli (NOT NULL, UNIQUE, CHECK, chiavi esterne) mantengono validi i dati.
> - `::tipo` converte; i join `LATERAL` possono calcolare subquery per ogni riga.
