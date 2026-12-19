## Database relazionali

Un database relazionale memorizza i dati in **tabelle**. Ogni tabella ha **colonne** con un nome (cosa viene memorizzato) e **righe** (un record ciascuna). La maggior parte delle tabelle ha una **chiave primaria** — una colonna il cui valore identifica in modo univoco ogni riga, spesso `id`.

Questo corso usa il piccolo database di un negozio online con quattro tabelle:

| Tabella | Una riga è… | Colonne principali |
|-------|-------------|-------------|
| `customers` | un cliente | `id`, `name`, `email`, `city`, `joined_on` |
| `products` | un prodotto | `id`, `name`, `category`, `price`, `stock` |
| `orders` | un ordine | `id`, `customer_id`, `ordered_on`, `status` |
| `order_items` | una riga prodotto di un ordine | `order_id`, `product_id`, `quantity`, `unit_price` |

Gli esempi hanno questi dati già caricati. Premi **Provalo**, poi modifica la query ed eseguila di nuovo. Nel playground SQL puoi caricare gli stessi dati con **Carica dataset › Shop** ed esplorarne lo schema.

## SELECT … FROM

`SELECT` sceglie le colonne, `FROM` sceglie la tabella:

```sql dataset=shop
SELECT name, city FROM customers;
```

`SELECT *` restituisce tutte le colonne — comodo per esplorare, ma nel codice reale elenca le colonne che ti servono: documenta l'intenzione e non si rompe quando si aggiungono colonne.

```sql dataset=shop
SELECT * FROM products LIMIT 3;
```

## Espressioni e alias

Puoi calcolare valori; `AS` dà un nome leggibile alla colonna del risultato:

```sql dataset=shop
SELECT name,
       price,
       price * 1.22 AS price_with_vat,
       stock * price AS stock_value
FROM products;
```

Le parole chiave SQL non distinguono maiuscole e minuscole; scriverle in MAIUSCOLO è una convenzione comune che le separa dai nomi di tabelle e colonne. Le stringhe usano gli **apici singoli**: `'Books'`.

## DISTINCT

`DISTINCT` toglie le righe duplicate dal risultato:

```sql dataset=shop
SELECT DISTINCT category FROM products;
```

```quiz id=sql-sel-q1 type=single skill=sql-select
? Quale query elenca solo gli indirizzi email di tutti i clienti?
+ `SELECT email FROM customers;`
- `SELECT customers FROM email;`
- `SELECT * FROM customers WHERE email;`
- `GET email FROM customers;`
> `SELECT` indica le colonne, `FROM` la tabella.
```

```quiz id=sql-sel-q2 type=multiple skill=sql-select
? Quali affermazioni su `SELECT DISTINCT city FROM customers;` sono vere? Seleziona tutte le risposte corrette.
+ Ogni città compare una sola volta nel risultato
+ `NULL` (una città mancante) compare al massimo una volta
- Cancella dalla tabella i clienti duplicati
> SELECT non modifica mai i dati; DISTINCT agisce solo sul risultato.
```

```quiz id=sql-sel-q3 type=fill skill=sql-select
? Completa la query in modo che la colonna calcolata si chiami `total`: `SELECT quantity * unit_price ___ total FROM order_items;`
= AS
== as
> `AS` dà un nome a una colonna del risultato (in molti database è facoltativo, ma più chiaro).
```

> [!NOTE] L'ordine non è garantito
> Senza `ORDER BY`, un database può restituire le righe in qualsiasi ordine. Non contare mai sull'ordine che vedi per caso — la prossima lezione mostra come ordinare.

```exercise
sql-ex-select
```

> [!SUMMARY]
> - Le tabelle hanno colonne e righe; una chiave primaria identifica ogni riga.
> - `SELECT colonne FROM tabella;` — evita `*` nel codice reale.
> - Calcola espressioni e dagli un nome con `AS`; `DISTINCT` toglie i duplicati.
