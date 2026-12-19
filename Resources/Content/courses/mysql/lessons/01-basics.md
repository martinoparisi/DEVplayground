## The web's workhorse database

MySQL powers a huge part of the web: WordPress, Drupal, many SaaS products and large services. Standard SQL works as you learned it; MySQL adds its own types, functions and conventions — and a few differences worth knowing.

> [!NOTE] Running MySQL here
> Examples run on a real MySQL 8.4 server in a Docker container (enable it in **Settings › Runtimes**). Each run uses a fresh database that is deleted afterwards. The SQL playground can switch its engine to MySQL for persistent experiments.

## Creating tables

```mysql
CREATE TABLE members (
    id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email      VARCHAR(255) NOT NULL UNIQUE,
    name       VARCHAR(100) NOT NULL,
    plan       ENUM('free', 'pro', 'team') NOT NULL DEFAULT 'free',
    credits    DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    joined_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;

INSERT INTO members (email, name, plan, credits) VALUES
    ('ada@example.com', 'Ada', 'pro', 12.50),
    ('linus@example.com', 'Linus', DEFAULT, 0);
SELECT LAST_INSERT_ID() AS first_id_of_last_insert;

SELECT id, name, plan, credits FROM members ORDER BY id;
```

- `AUTO_INCREMENT` generates ids; `LAST_INSERT_ID()` returns the first id of the last insert in your session.
- `VARCHAR(n)` is the usual text type for indexed columns; `TEXT` can't be fully indexed without a prefix length.
- `ENUM` restricts a column to a fixed list of strings (handy, but changing the list requires `ALTER TABLE`).
- `UNSIGNED` integers can't be negative and double the positive range.

## Inspecting the schema

```mysql
CREATE TABLE notes (id INT AUTO_INCREMENT PRIMARY KEY, body TEXT NOT NULL, pinned BOOLEAN NOT NULL DEFAULT FALSE);
SHOW TABLES;
DESCRIBE notes;
```

`BOOLEAN` is an alias for `TINYINT(1)`: `TRUE` is 1 and `FALSE` is 0.

> [!MISTAKE] Strings in double quotes
> In MySQL, `"text"` is a string literal by default, but in standard SQL (and PostgreSQL) double quotes mean identifiers. Use single quotes for strings and backticks (`` `order` ``) for identifiers that clash with keywords.

```quiz id=my-basics-q1 type=single skill=my-basics
? Which column definition gives automatically increasing ids?
+ `id INT AUTO_INCREMENT PRIMARY KEY`
- `id INT SERIAL`
- `id INT GENERATED ALWAYS AS IDENTITY` (the only MySQL syntax)
- `id INT DEFAULT NEXT`
> AUTO_INCREMENT is MySQL's mechanism.
```

```quiz id=my-basics-q2 type=truefalse skill=my-basics
? `ENUM('free', 'pro')` rejects (in strict mode) an insert of the value 'gold'.
= true
> MySQL 8's default strict SQL mode raises an error for invalid ENUM values.
```

```exercise
my-ex-members
```

> [!SUMMARY]
> - `AUTO_INCREMENT` keys, `VARCHAR` for indexed text, `DECIMAL` for money, `DATETIME`/`TIMESTAMP` for time.
> - `ENUM` for small fixed sets; `BOOLEAN` is `TINYINT(1)`.
> - `SHOW TABLES` and `DESCRIBE t` inspect the schema; single quotes for strings, backticks for identifiers.
