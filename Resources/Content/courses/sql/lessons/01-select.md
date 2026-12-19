## Relational databases

A relational database stores data in **tables**. Each table has named **columns** (what is stored) and **rows** (one record each). Most tables have a **primary key** — a column whose value uniquely identifies each row, often `id`.

This course uses a small online shop database with four tables:

| Table | One row is… | Key columns |
|-------|-------------|-------------|
| `customers` | a customer | `id`, `name`, `email`, `city`, `joined_on` |
| `products` | a product | `id`, `name`, `category`, `price`, `stock` |
| `orders` | an order | `id`, `customer_id`, `ordered_on`, `status` |
| `order_items` | one product line of an order | `order_id`, `product_id`, `quantity`, `unit_price` |

The examples are preloaded with this data. Press **Try it**, then edit the query and run it again. In the SQL Playground you can load the same data with **Load dataset › Shop** and explore its schema.

## SELECT … FROM

`SELECT` chooses columns, `FROM` chooses the table:

```sql dataset=shop
SELECT name, city FROM customers;
```

`SELECT *` returns every column — handy for exploring, but in real code list the columns you need: it documents intent and doesn't break when columns are added.

```sql dataset=shop
SELECT * FROM products LIMIT 3;
```

## Expressions and aliases

You can compute values; `AS` gives the result column a readable name:

```sql dataset=shop
SELECT name,
       price,
       price * 1.22 AS price_with_vat,
       stock * price AS stock_value
FROM products;
```

SQL keywords are case-insensitive; writing them in UPPERCASE is a common convention that separates them from table and column names. Strings use **single quotes**: `'Books'`.

## DISTINCT

`DISTINCT` removes duplicate rows from the result:

```sql dataset=shop
SELECT DISTINCT category FROM products;
```

```quiz id=sql-sel-q1 type=single skill=sql-select
? Which query lists only the email addresses of all customers?
+ `SELECT email FROM customers;`
- `SELECT customers FROM email;`
- `SELECT * FROM customers WHERE email;`
- `GET email FROM customers;`
> `SELECT` names the columns, `FROM` the table.
```

```quiz id=sql-sel-q2 type=multiple skill=sql-select
? Which statements about `SELECT DISTINCT city FROM customers;` are true? Select all that apply.
+ Each city appears once in the result
+ `NULL` (a missing city) appears at most once
- It deletes duplicate customers from the table
> SELECT never changes data; DISTINCT only affects the result.
```

```quiz id=sql-sel-q3 type=fill skill=sql-select
? Complete the query so the computed column is called `total`: `SELECT quantity * unit_price ___ total FROM order_items;`
= AS
== as
> `AS` names an output column (it is optional in many databases, but clearer).
```

> [!NOTE] Order is not guaranteed
> Without `ORDER BY`, a database may return rows in any order. Never rely on the order you happen to see — the next lesson shows how to sort.

```exercise
sql-ex-select
```

> [!SUMMARY]
> - Tables have columns and rows; a primary key identifies each row.
> - `SELECT columns FROM table;` — avoid `*` in real code.
> - Compute expressions and name them with `AS`; `DISTINCT` removes duplicates.
