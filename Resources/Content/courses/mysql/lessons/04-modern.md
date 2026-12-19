## Upserts

`INSERT … ON DUPLICATE KEY UPDATE` inserts a row or, when a PRIMARY KEY or UNIQUE index would be violated, updates the existing row instead. A row alias (`AS new`) refers to the values you tried to insert:

```mysql
CREATE TABLE page_views (page VARCHAR(100) PRIMARY KEY, views INT NOT NULL);
INSERT INTO page_views VALUES ('/home', 1) AS new ON DUPLICATE KEY UPDATE views = page_views.views + new.views;
INSERT INTO page_views VALUES ('/home', 1), ('/about', 1) AS new ON DUPLICATE KEY UPDATE views = page_views.views + new.views;
SELECT * FROM page_views ORDER BY page;
```

(`INSERT IGNORE` skips duplicates silently; `REPLACE` deletes and re-inserts — usually not what you want.)

## JSON columns

MySQL has a native `JSON` type with path expressions (`$.key`, `$.list[0]`). The `->` operator extracts JSON and `->>` extracts and unquotes text:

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

## Window functions

Since MySQL 8, window functions work just like in PostgreSQL:

```mysql dataset=shop
SELECT name, category, price,
       RANK() OVER (PARTITION BY category ORDER BY price DESC)  AS rank_in_category,
       ROUND(price / SUM(price) OVER (PARTITION BY category) * 100, 1) AS pct_of_category
FROM products
ORDER BY category, rank_in_category;
```

```quiz id=my-modern-q1 type=single skill=my-modern
? `stock` has PRIMARY KEY `sku` and a row ('mug', 5). What does `INSERT INTO stock VALUES ('mug', 3) AS n ON DUPLICATE KEY UPDATE qty = stock.qty + n.qty` leave?
+ ('mug', 8)
- ('mug', 3)
- Two rows for mug
- An error
> The duplicate key turns the insert into an update that adds the quantities.
```

```quiz id=my-modern-q2 type=single skill=my-modern
? `data` is `{"name": "Ada"}`. What does `data->>'$.name'` return?
+ `Ada` (unquoted text)
- `"Ada"` (a JSON string)
- `$.name`
- NULL
> ->> extracts and unquotes; -> would return the JSON value "Ada".
```

```exercise
my-ex-leaderboard
```

> [!SUMMARY]
> - `ON DUPLICATE KEY UPDATE` (with a row alias) implements upserts.
> - JSON columns with `->`, `->>`, `JSON_CONTAINS`, `JSON_LENGTH`.
> - MySQL 8 supports window functions: `RANK`, `ROW_NUMBER`, aggregates `OVER (…)`.
