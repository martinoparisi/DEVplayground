## Upsert

`INSERT … ON DUPLICATE KEY UPDATE` inserisce una riga o, quando verrebbe violata una PRIMARY KEY o un indice UNIQUE, aggiorna invece la riga esistente. Un alias di riga (`AS new`) si riferisce ai valori che hai provato a inserire:

```mysql
CREATE TABLE page_views (page VARCHAR(100) PRIMARY KEY, views INT NOT NULL);
INSERT INTO page_views VALUES ('/home', 1) AS new ON DUPLICATE KEY UPDATE views = page_views.views + new.views;
INSERT INTO page_views VALUES ('/home', 1), ('/about', 1) AS new ON DUPLICATE KEY UPDATE views = page_views.views + new.views;
SELECT * FROM page_views ORDER BY page;
```

(`INSERT IGNORE` salta in silenzio i duplicati; `REPLACE` cancella e reinserisce — di solito non è ciò che vuoi.)

## Colonne JSON

MySQL ha un tipo `JSON` nativo con espressioni di percorso (`$.key`, `$.list[0]`). L'operatore `->` estrae JSON e `->>` estrae e toglie le virgolette al testo:

```mysql
CREATE TABLE profiles (id INT PRIMARY KEY, data JSON NOT NULL);
INSERT INTO profiles VALUES
    (1, '{"name": "Ada", "langs": ["en", "fr"], "settings": {"theme": "dark"}}'),
    (2, '{"name": "Linus", "langs": ["fi", "en", "sv"], "settings": {"theme": "light"}}');

SELECT id,
       data->>'$.name'                AS name,
       data->>'$.settings.theme'      AS theme,
       JSON_LENGTH(data, '$.langs')   AS languages
FROM profiles
WHERE JSON_CONTAINS(data->'$.langs', '"en"')
ORDER BY id;
```

## Funzioni finestra

Da MySQL 8, le funzioni finestra funzionano proprio come in PostgreSQL:

```mysql dataset=shop
SELECT name, category, price,
       RANK() OVER (PARTITION BY category ORDER BY price DESC)  AS rank_in_category,
       ROUND(price / SUM(price) OVER (PARTITION BY category) * 100, 1) AS pct_of_category
FROM products
ORDER BY category, rank_in_category;
```

```quiz id=my-modern-q1 type=single skill=my-modern
? `stock` ha PRIMARY KEY `sku` e una riga ('mug', 5). Che cosa lascia `INSERT INTO stock VALUES ('mug', 3) AS n ON DUPLICATE KEY UPDATE qty = stock.qty + n.qty`?
+ ('mug', 8)
- ('mug', 3)
- Due righe per mug
- Un errore
> La chiave duplicata trasforma l'inserimento in un aggiornamento che somma le quantità.
```

```quiz id=my-modern-q2 type=single skill=my-modern
? `data` è `{"name": "Ada"}`. Che cosa restituisce `data->>'$.name'`?
+ `Ada` (testo senza virgolette)
- `"Ada"` (una stringa JSON)
- `$.name`
- NULL
> ->> estrae e toglie le virgolette; -> restituirebbe il valore JSON "Ada".
```

```exercise
my-ex-leaderboard
```

> [!SUMMARY]
> - `ON DUPLICATE KEY UPDATE` (con un alias di riga) implementa gli upsert.
> - Colonne JSON con `->`, `->>`, `JSON_CONTAINS`, `JSON_LENGTH`.
> - MySQL 8 supporta le funzioni finestra: `RANK`, `ROW_NUMBER`, aggregazioni `OVER (…)`.
