## JSONB: documenti dentro un database relazionale

Alcuni dati sono per natura semi-strutturati: attributi dei prodotti che cambiano a seconda della categoria, payload delle API, preferenze degli utenti. Il tipo `jsonb` di PostgreSQL memorizza il JSON in una forma binaria e indicizzabile e include operatori per interrogarlo:

| Operatore | Significato | Esempio |
|----------|---------|---------|
| `->` | prende il campo come JSONB | `specs -> 'size'` |
| `->>` | prende il campo come testo | `specs ->> 'color'` |
| `#>>` | prende un percorso annidato come testo | `specs #>> '{dimensions,width}'` |
| `@>` | contiene | `specs @> '{"wireless": true}'` |
| `?` | ha la chiave | `specs ? 'battery'` |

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

Aggiornare una parte di un documento usa `jsonb_set` o l'operatore di unione `||`:

```postgresql
CREATE TABLE settings (user_id int PRIMARY KEY, prefs jsonb NOT NULL);
INSERT INTO settings VALUES (1, '{"theme": "light", "lang": "en"}');
UPDATE settings SET prefs = prefs || '{"theme": "dark"}' WHERE user_id = 1;
UPDATE settings SET prefs = jsonb_set(prefs, '{notifications}', 'true') WHERE user_id = 1;
SELECT prefs ->> 'theme' AS theme, prefs ->> 'lang' AS lang, prefs -> 'notifications' AS notifications FROM settings;
```

## Array

Le colonne possono contenere array di qualsiasi tipo. `ANY` verifica l'appartenenza, `unnest` trasforma un array in righe:

```postgresql
CREATE TABLE articles (id int PRIMARY KEY, title text, tags text[]);
INSERT INTO articles VALUES
    (1, 'Window functions', ARRAY['sql', 'postgres']),
    (2, 'JSONB in practice', ARRAY['postgres', 'json']),
    (3, 'React hooks', ARRAY['javascript']);

SELECT title FROM articles WHERE 'postgres' = ANY(tags) ORDER BY id;
SELECT tag, count(*) FROM articles, unnest(tags) AS tag GROUP BY tag ORDER BY count(*) DESC, tag;
```

> [!WARNING] Non nascondere lo schema nel JSON
> Se interroghi sempre un campo, filtri su di esso o fai join attraverso di esso, merita una colonna vera (con un tipo e dei vincoli). JSONB brilla per la parte *variabile* dei dati.

```quiz id=pg-json-q1 type=single skill=pg-json
? `specs` è `{"size": 27}`. Che tipo restituisce `specs ->> 'size'`?
+ text (la stringa "27")
- integer
- jsonb
- numeric
> `->>` restituisce sempre testo; convertilo con `::int` se serve.
```

```quiz id=pg-json-q2 type=single skill=pg-json
? Quale condizione trova le righe il cui JSONB contiene `"wireless": true`?
+ `specs @> '{"wireless": true}'`
- `specs = '{"wireless": true}'`
- `specs -> 'wireless' = 'true'::text`
- `'wireless' IN specs`
> @> verifica il contenimento e può usare un indice GIN.
```

```exercise
pg-ex-jsonb
```

> [!SUMMARY]
> - `jsonb` memorizza documenti; `->`, `->>`, `#>>`, `@>`, `?` li interrogano; `||` e `jsonb_set` li aggiornano.
> - Array + `ANY` + `unnest` gestiscono liste semplici come i tag.
> - Tieni come colonne vere i campi interrogati spesso.
