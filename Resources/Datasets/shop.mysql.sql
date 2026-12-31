-- MySQL variant of shop.sql (TEXT columns become VARCHAR so they can be keys, REAL becomes DECIMAL).
-- Sample online shop: customers, products, orders and order lines.
CREATE TABLE customers (
    id        INTEGER PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    email     VARCHAR(100) NOT NULL UNIQUE,
    city      VARCHAR(100),
    joined_on VARCHAR(100) NOT NULL
);

CREATE TABLE products (
    id       INTEGER PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    category VARCHAR(100) NOT NULL,
    price    DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock    INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE orders (
    id          INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    ordered_on  VARCHAR(100) NOT NULL,
    status      VARCHAR(100) NOT NULL CHECK (status IN ('pending', 'shipped', 'delivered', 'cancelled'))
);

CREATE TABLE order_items (
    order_id   INTEGER NOT NULL REFERENCES orders(id),
    product_id INTEGER NOT NULL REFERENCES products(id),
    quantity   INTEGER NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customers (id, name, email, city, joined_on) VALUES
 (1, 'Ada Lovelace', 'ada@example.com', 'London', '2025-01-12'),
 (2, 'Linus Torvalds', 'linus@example.com', 'Helsinki', '2025-02-03'),
 (3, 'Grace Hopper', 'grace@example.com', 'New York', '2025-02-20'),
 (4, 'Margaret Hamilton', 'margaret@example.com', 'Boston', '2025-03-15'),
 (5, 'Alan Turing', 'alan@example.com', 'London', '2025-04-01'),
 (6, 'Katherine Johnson', 'katherine@example.com', 'New York', '2025-05-09'),
 (7, 'Guido van Rossum', 'guido@example.com', 'Amsterdam', '2025-06-21'),
 (8, 'Barbara Liskov', 'barbara@example.com', 'Boston', '2025-07-30'),
 (9, 'Dennis Ritchie', 'dennis@example.com', NULL, '2025-09-02'),
 (10, 'Frances Allen', 'frances@example.com', 'New York', '2025-10-18');

INSERT INTO products (id, name, category, price, stock) VALUES
 (1, 'Mechanical keyboard', 'Electronics', 89.90, 25),
 (2, 'USB-C hub', 'Electronics', 34.50, 60),
 (3, '27-inch monitor', 'Electronics', 249.00, 8),
 (4, 'Noise-cancelling headphones', 'Electronics', 179.00, 12),
 (5, 'The Pragmatic Programmer', 'Books', 39.90, 30),
 (6, 'Clean Code', 'Books', 32.00, 18),
 (7, 'Python Crash Course', 'Books', 29.50, 40),
 (8, 'SQL Pocket Guide', 'Books', 14.99, 55),
 (9, 'Desk lamp', 'Home', 24.00, 35),
 (10, 'Ergonomic chair', 'Home', 299.00, 5),
 (11, 'Coffee mug', 'Home', 9.90, 120),
 (12, 'Notebook (dotted)', 'Stationery', 6.50, 200),
 (13, 'Fountain pen', 'Stationery', 45.00, 15),
 (14, 'Sticky notes', 'Stationery', 3.20, 300);

INSERT INTO orders (id, customer_id, ordered_on, status) VALUES
 (1, 1, '2025-03-01', 'delivered'),
 (2, 2, '2025-03-05', 'delivered'),
 (3, 1, '2025-04-11', 'delivered'),
 (4, 3, '2025-04-19', 'shipped'),
 (5, 4, '2025-05-02', 'delivered'),
 (6, 5, '2025-05-20', 'cancelled'),
 (7, 6, '2025-06-08', 'delivered'),
 (8, 3, '2025-07-14', 'delivered'),
 (9, 7, '2025-08-01', 'shipped'),
 (10, 1, '2025-09-09', 'pending'),
 (11, 8, '2025-10-03', 'delivered'),
 (12, 6, '2025-10-27', 'pending');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
 (1, 1, 1, 89.90), (1, 5, 1, 39.90),
 (2, 3, 2, 249.00),
 (3, 8, 3, 14.99), (3, 12, 5, 6.50),
 (4, 4, 1, 179.00), (4, 11, 2, 9.90),
 (5, 10, 1, 299.00),
 (6, 2, 1, 34.50),
 (7, 6, 1, 32.00), (7, 7, 1, 29.50), (7, 14, 10, 3.20),
 (8, 9, 2, 24.00),
 (9, 1, 1, 89.90), (9, 2, 1, 34.50),
 (10, 13, 1, 45.00),
 (11, 5, 2, 39.90), (11, 3, 1, 249.00),
 (12, 11, 4, 9.90);
