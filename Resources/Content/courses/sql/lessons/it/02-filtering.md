## WHERE

`WHERE` tiene solo le righe per cui una condizione è vera:

```sql dataset=shop
SELECT name, price
FROM products
WHERE category = 'Books' AND price < 35;
```

Gli operatori di confronto sono `=`, `<>` (o `!=`), `<`, `<=`, `>`, `>=`. Combina le condizioni con `AND`, `OR` e `NOT`, usando le parentesi quando mescoli `AND` e `OR`:

```sql dataset=shop
SELECT name, category, price
FROM products
WHERE (category = 'Books' OR category = 'Stationery') AND price > 10;
```

## Operatori comodi

| Operatore | Esempio | Significato |
|----------|---------|---------|
| `IN` | `status IN ('pending', 'shipped')` | Corrisponde a uno qualsiasi dei valori della lista |
| `BETWEEN` | `price BETWEEN 10 AND 50` | Intervallo con estremi inclusi |
| `LIKE` | `email LIKE '%@example.com'` | Schema: `%` qualsiasi testo, `_` un carattere |
| `IS NULL` | `city IS NULL` | Valore mancante |

```sql dataset=shop
SELECT id, ordered_on, status
FROM orders
WHERE status IN ('pending', 'shipped')
  AND ordered_on BETWEEN '2025-04-01' AND '2025-12-31';
```

Le date memorizzate come testo ISO (`YYYY-MM-DD`) si confrontano correttamente come stringhe — uno dei motivi per cui il formato ISO è lo standard.

## NULL non è un valore

`NULL` significa «sconosciuto» o «mancante». Qualsiasi confronto con `NULL` — perfino `NULL = NULL` — non è vero, quindi `WHERE city = NULL` non trova nulla. Usa `IS NULL` / `IS NOT NULL`:

```sql dataset=shop
SELECT name FROM customers WHERE city IS NULL;
```

> [!MISTAKE] `= NULL`
> `WHERE city = NULL` restituisce in silenzio zero righe. Il database non è rotto: il confronto è sconosciuto, e lo sconosciuto viene trattato come falso.

## ORDER BY e LIMIT

`ORDER BY` ordina il risultato (in modo crescente per default, `DESC` per decrescente). Più colonne risolvono i pareggi. `LIMIT` tiene le prime *n* righe — insieme rispondono alle domande «i primi N»:

```sql dataset=shop
SELECT name, price
FROM products
ORDER BY price DESC, name
LIMIT 5;
```

Le clausole devono comparire in quest'ordine: `SELECT … FROM … WHERE … ORDER BY … LIMIT`.

```quiz id=sql-filter-q1 type=single skill=sql-filter
? Quale condizione trova i clienti la cui email termina con `@example.com`?
- `email = '@example.com'`
+ `email LIKE '%@example.com'`
- `email LIKE '@example.com%'`
- `email IN '@example.com'`
> `%` corrisponde a qualsiasi testo prima del dominio.
```

```quiz id=sql-filter-q2 type=single skill=sql-filter
? Quante righe restituisce `SELECT * FROM customers WHERE city = NULL;`?
+ Sempre zero
- I clienti senza città
- Tutti i clienti
> I confronti con NULL non sono mai veri; usa `IS NULL`.
```

```quiz id=sql-filter-q3 type=multiple skill=sql-filter
? Quali sono equivalenti a `price BETWEEN 10 AND 20`? Seleziona tutte le risposte corrette.
+ `price >= 10 AND price <= 20`
- `price > 10 AND price < 20`
+ `NOT (price < 10 OR price > 20)`
> BETWEEN include entrambi gli estremi.
```

```exercise
sql-ex-filter
```

> [!SUMMARY]
> - `WHERE` filtra le righe; combina con `AND`/`OR`/`NOT` e le parentesi.
> - `IN`, `BETWEEN`, `LIKE` abbreviano le condizioni comuni.
> - Verifica i valori mancanti con `IS NULL`, mai con `= NULL`.
> - `ORDER BY … [DESC]` ordina; `LIMIT n` tiene le prime n righe.
