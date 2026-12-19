## Le date in SQLite

SQLite memorizza le date come testo in formato ISO (`YYYY-MM-DD`), che si ordina e si confronta correttamente. Le funzioni sulle date leggono e producono quel formato:

```sql
SELECT date('2025-03-31', '+1 month')  AS plus_month,
       date('2025-03-15', 'start of month') AS month_start,
       date('2025-03-15', '+7 days')   AS next_week,
       strftime('%Y', '2025-03-15')    AS year,
       strftime('%w', '2025-03-15')    AS weekday_0_sunday,
       julianday('2025-12-25') - julianday('2025-03-15') AS days_between;
```

`strftime(formato, data)` estrae parti di una data o la formatta: `%Y` anno, `%m` mese, `%d` giorno, `%w` giorno della settimana (0 = domenica). `julianday` trasforma una data in un numero di giorni, quindi sottraendone due si misurano gli intervalli.

> [!NOTE] Altri database
> PostgreSQL e MySQL hanno veri tipi data e funzioni diverse (`date_trunc`, `EXTRACT`, `DATE_FORMAT`, `INTERVAL '1 month'`). Le idee sono le stesse; cambia la scrittura.

## Raggruppare per periodo

```sql dataset=shop
SELECT strftime('%Y-%m', ordered_on) AS month,
       COUNT(*) AS orders,
       SUM(status = 'cancelled') AS cancelled
FROM orders
GROUP BY month
ORDER BY month;
```

In SQLite un confronto vale 1 o 0, quindi `SUM(status = 'cancelled')` conta le righe corrispondenti.

Quanto tempo dopo l'iscrizione ogni cliente ha fatto il suo primo ordine?

```sql dataset=shop
SELECT c.name,
       c.joined_on,
       MIN(o.ordered_on) AS first_order,
       CAST(julianday(MIN(o.ordered_on)) - julianday(c.joined_on) AS INTEGER) AS days_to_first_order
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY days_to_first_order;
```

```quiz id=sql2-date-q1 type=single skill=sql2-functions
? Quale espressione dà `'2025-07'` per la data `'2025-07-14'`?
- `strftime('%m-%Y', '2025-07-14')`
+ `strftime('%Y-%m', '2025-07-14')`
- `date('2025-07-14', 'start of month')`
- `substr('2025-07-14', 1, 4)`
> `%Y-%m` formatta anno e mese; `start of month` darebbe `2025-07-01`.
```

## Lavorare con il testo

```sql dataset=shop
SELECT name,
       upper(substr(name, 1, 1)) || lower(substr(name, 2)) AS tidy,
       length(name) AS chars,
       substr(email, instr(email, '@') + 1) AS domain,
       replace(name, ' ', '_') AS slug,
       trim('  padded  ') AS trimmed
FROM customers
WHERE name LIKE '%a%' COLLATE NOCASE
ORDER BY name
LIMIT 4;
```

`||` concatena, `substr(testo, inizio, lunghezza)` taglia (le posizioni partono da 1), `instr` trova la posizione di una sottostringa, e `LIKE` confronta con uno schema: `%` qualsiasi sequenza, `_` un carattere.

```quiz id=sql2-date-q2 type=truefalse skill=sql2-functions
? In SQLite, confrontare stringhe di date ISO come `'2025-03-01' < '2025-10-01'` dà la risposta cronologica giusta.
= true
> Le date ISO sono scritte dall'unità più grande alla più piccola con larghezze fisse, quindi l'ordine del testo coincide con l'ordine nel tempo.
```

```quiz id=sql2-date-q3 type=fill skill=sql2-functions
? Completa per ottenere la parte di `email` dopo la `@`: `substr(email, ___(email, '@') + 1)`
= instr
> `instr` restituisce la posizione della `@`; il dominio inizia un carattere dopo.
```

```exercise
sql2-ex-cohorts
```

> [!SUMMARY]
> - In SQLite le date sono testo ISO: `date()` le sposta, `strftime()` le formatta, `julianday()` misura gli intervalli.
> - Raggruppa per `strftime('%Y-%m', data)` per i report mensili.
> - Testo: `||`, `substr`, `instr`, `replace`, `upper`/`lower`, `trim`, `LIKE`.
