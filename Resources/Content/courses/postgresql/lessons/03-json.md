## JSONB: documents inside a relational database

Some data is naturally semi-structured: product attributes that differ per category, API payloads, user preferences. PostgreSQL's `jsonb` type stores JSON in a binary, indexable form and comes with operators to query it:

| Operator | Meaning | Example |
|----------|---------|---------|
| `->` | get field as JSONB | `specs -> 'size'` |
| `->>` | get field as text | `specs ->> 'color'` |
| `#>>` | get nested path as text | `specs #>> '{dimensions,width}'` |
| `@>` | contains | `specs @> '{"wireless": true}'` |
| `?` | has key | `specs ? 'battery'` |

```postgresql
CREATE TABLE gadgets (
    id    bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name  text NOT NULL,
    specs jsonb NOT NULL DEFAULT '{}'
);

INSERT INTO gadgets (name, specs) VALUES
    ('Keyboard', '{"wireless": true, "layout": "ISO", "battery": {"hours": 200}}'),
    ('Monitor', '{"size": 27, "panel": "IPS", "ports": ["HDMI", "USB-C"]}'),
    ('Mouse', '{"wireless": true, "dpi": 1600}');

SELECT name,
       specs ->> 'layout'                    AS layout,
       (specs #>> '{battery,hours}')::int    AS battery_hours,
       jsonb_array_length(coalesce(specs -> 'ports', '[]')) AS ports
FROM gadgets
WHERE specs @> '{"wireless": true}'
ORDER BY name;
```

Updating part of a document uses `jsonb_set` or the `||` merge operator:

```postgresql
CREATE TABLE settings (user_id int PRIMARY KEY, prefs jsonb NOT NULL);
INSERT INTO settings VALUES (1, '{"theme": "light", "lang": "en"}');
UPDATE settings SET prefs = prefs || '{"theme": "dark"}' WHERE user_id = 1;
UPDATE settings SET prefs = jsonb_set(prefs, '{notifications}', 'true') WHERE user_id = 1;
SELECT prefs ->> 'theme' AS theme, prefs ->> 'lang' AS lang, prefs -> 'notifications' AS notifications FROM settings;
```

## Arrays

Columns can hold arrays of any type. `ANY` tests membership, `unnest` turns an array into rows:

```postgresql
CREATE TABLE articles (id int PRIMARY KEY, title text, tags text[]);
INSERT INTO articles VALUES
    (1, 'Window functions', ARRAY['sql', 'postgres']),
    (2, 'JSONB in practice', ARRAY['postgres', 'json']),
    (3, 'React hooks', ARRAY['javascript']);

SELECT title FROM articles WHERE 'postgres' = ANY(tags) ORDER BY id;
SELECT tag, count(*) FROM articles, unnest(tags) AS tag GROUP BY tag ORDER BY count(*) DESC, tag;
```

> [!WARNING] Don't hide your schema in JSON
> If you always query a field, filter on it, or join through it, it deserves a real column (with a type and constraints). JSONB shines for the *variable* part of the data.

```quiz id=pg-json-q1 type=single skill=pg-json
? `specs` is `{"size": 27}`. What type does `specs ->> 'size'` return?
+ text (the string "27")
- integer
- jsonb
- numeric
> `->>` always returns text; cast it with `::int` if needed.
```

```quiz id=pg-json-q2 type=single skill=pg-json
? Which condition finds rows whose JSONB contains `"wireless": true`?
+ `specs @> '{"wireless": true}'`
- `specs = '{"wireless": true}'`
- `specs -> 'wireless' = 'true'::text`
- `'wireless' IN specs`
> @> tests containment and can use a GIN index.
```

```exercise
pg-ex-jsonb
```

> [!SUMMARY]
> - `jsonb` stores documents; `->`, `->>`, `#>>`, `@>`, `?` query them; `||` and `jsonb_set` update them.
> - Arrays + `ANY` + `unnest` handle simple lists such as tags.
> - Keep frequently queried fields as real columns.
