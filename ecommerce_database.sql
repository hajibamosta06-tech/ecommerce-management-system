CREATE DATABASE ecommerce_db;
USE ecommerce_db;
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    address VARCHAR(255)
);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    description VARCHAR(255),
    FOREIGN KEY (category_id)
        REFERENCES categories(category_id),
    CHECK (price >= 0),
    CHECK (stock_quantity >= 0)
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    order_status VARCHAR(30) DEFAULT 'Pending',
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),
    FOREIGN KEY (product_id)
        REFERENCES products(product_id),
    CHECK (quantity > 0),
    CHECK (unit_price >= 0)
);

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(50) NOT NULL,
    payment_status VARCHAR(30) DEFAULT 'Pending',
    amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);

CREATE TABLE shipments (
    shipment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    shipping_address VARCHAR(255) NOT NULL,
    shipping_date DATETIME,
    delivery_date DATETIME,
    tracking_number VARCHAR(100) UNIQUE,
    shipment_status VARCHAR(30) DEFAULT 'Preparing',
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);
SHOW TABLES;
INSERT INTO categories (category_name, description)
VALUES
('Electronics', 'Electronic devices and accessories'),
('Clothing', 'Clothes and fashion products'),
('Home & Kitchen', 'Household and kitchen products'),
('Beauty', 'Beauty and personal care products');
INSERT INTO customers
(first_name, last_name, email, phone, address)
VALUES
('Sara', 'Ahmed', 'sara@gmail.com', '1234567890', 'Nanjing, China'),
('Adam', 'Smith', 'adam@gmail.com', '1234567891', 'Shanghai, China'),
('Lina', 'Mohamed', 'lina@gmail.com', '1234567892', 'Beijing, China'),
('Youssef', 'Ali', 'youssef@gmail.com', '1234567893', 'Nanjing, China');
INSERT INTO products
(product_name, category_id, price, stock_quantity, description)
VALUES
('Laptop', 1, 5999.00, 15, 'Personal computer'),
('Wireless Headphones', 1, 299.00, 40, 'Bluetooth headphones'),
('Cotton T-Shirt', 2, 89.00, 100, 'Casual cotton shirt'),
('Coffee Maker', 3, 399.00, 20, 'Home coffee machine'),
('Face Cream', 4, 129.00, 50, 'Moisturizing face cream');
INSERT INTO orders
(customer_id, order_status, total_amount)
VALUES
(1, 'Completed', 6298.00),
(2, 'Processing', 388.00),
(3, 'Pending', 399.00);
INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 5999.00),
(1, 2, 1, 299.00),
(2, 3, 1, 89.00),
(2, 5, 1, 129.00),
(2, 2, 1, 170.00),
(3, 4, 1, 399.00);
INSERT INTO payments
(order_id, payment_method, payment_status, amount)
VALUES
(1, 'Credit Card', 'Paid', 6298.00),
(2, 'Alipay', 'Paid', 388.00),
(3, 'WeChat Pay', 'Pending', 399.00);
INSERT INTO shipments
(order_id, shipping_address, tracking_number, shipment_status)
VALUES
(1, 'Nanjing, China', 'TRK10001', 'Delivered'),
(2, 'Shanghai, China', 'TRK10002', 'Preparing');
SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM payments;
SELECT * FROM shipments;
SELECT
    customers.first_name,
    customers.last_name,
    orders.order_id,
    orders.order_date,
    orders.total_amount,
    orders.order_status
FROM customers
JOIN orders
ON customers.customer_id = orders.customer_id;
SELECT
    products.product_name,
    categories.category_name,
    products.price,
    products.stock_quantity
FROM products
JOIN categories
ON products.category_id = categories.category_id;
SELECT SUM(total_amount) AS total_sales
FROM orders
WHERE order_status = 'Completed';
SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM payments;
SELECT * FROM shipments;
SELECT product_name, price
FROM products
WHERE price < 500;
SELECT product_name, stock_quantity
FROM products
WHERE stock_quantity < 30;
SELECT AVG(price) AS average_price
FROM products;
SELECT COUNT(*) AS total_customers
FROM customers;
SELECT
    c.first_name,
    c.last_name,
    o.order_id,
    o.total_amount,
    o.order_status
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id;
SELECT SUM(total_amount) AS completed_sales
FROM orders
WHERE order_status = 'Completed';
USE ecommerce_db;

CREATE INDEX idx_products_name
ON products(product_name);

CREATE INDEX idx_orders_date
ON orders(order_date);

CREATE INDEX idx_orders_status
ON orders(order_status);

CREATE INDEX idx_customers_name
ON customers(last_name, first_name);
SHOW INDEX FROM products;
SHOW INDEX FROM orders;
CREATE VIEW product_details AS
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock_quantity
FROM products p
JOIN categories c
ON p.category_id = c.category_id;
SELECT * FROM product_details;
CREATE VIEW customer_orders AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    o.order_id,
    o.order_date,
    o.total_amount,
    o.order_status
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id;
SELECT * FROM customer_orders;
CREATE VIEW payment_details AS
SELECT
    p.payment_id,
    o.order_id,
    c.first_name,
    c.last_name,
    p.payment_method,
    p.payment_status,
    p.amount
FROM payments p
JOIN orders o
ON p.order_id = o.order_id
JOIN customers c
ON o.customer_id = c.customer_id;
SELECT * FROM payment_details;
SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';
SELECT product_name, price
FROM products
ORDER BY price DESC
LIMIT 1;
SELECT
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM categories c
LEFT JOIN products p
ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name;
SELECT
    order_status,
    SUM(total_amount) AS total_amount
FROM orders
GROUP BY order_status;
SELECT DISTINCT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id;
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity_sold DESC;
SELECT
    payment_id,
    order_id,
    payment_method,
    amount
FROM payments
WHERE payment_status = 'Pending';
EXPLAIN
SELECT *
FROM products
WHERE product_name = 'Laptop';
SELECT
    product_name,
    price
FROM products
WHERE product_name = 'Laptop';
SELECT
    product_name,
    price
FROM products
WHERE price < 500;
SELECT
    TABLE_NAME,
    TABLE_ROWS,
    ROUND(DATA_LENGTH / 1024, 2) AS data_size_kb,
    ROUND(INDEX_LENGTH / 1024, 2) AS index_size_kb
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db';
SHOW INDEX FROM products;
SELECT
    c.first_name,
    c.last_name,
    o.order_id,
    o.total_amount,
    o.order_status
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id;
SELECT
    TABLE_NAME,
    TABLE_ROWS,
    ROUND(DATA_LENGTH / 1024, 2) AS data_size_kb,
    ROUND(INDEX_LENGTH / 1024, 2) AS index_size_kb
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db';
USE ecommerce_db;
SHOW TABLES;
SELECT * FROM customers;
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock_quantity
FROM products p
JOIN categories c
ON p.category_id = c.category_id;
SELECT
    c.first_name,
    c.last_name,
    o.order_id,
    o.order_date,
    o.total_amount,
    o.order_status
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id;
SELECT * FROM order_items;
SELECT * FROM payments;
SHOW INDEX FROM products;
SHOW INDEX FROM orders;
SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';
SELECT * FROM product_details;
SELECT
    TABLE_NAME,
    TABLE_ROWS,
    ROUND(DATA_LENGTH / 1024, 2) AS data_size_kb,
    ROUND(INDEX_LENGTH / 1024, 2) AS index_size_kb
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db';
SELECT * FROM shipments;
USE ecommerce_db;

SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';
SELECT COUNT(*) AS total_customers
FROM customers;
SELECT COUNT(*) AS total_products
FROM products;
SELECT AVG(price) AS average_product_price
FROM products;
SELECT SUM(total_amount) AS total_order_value
FROM orders;
SELECT
    order_status,
    COUNT(*) AS number_of_orders
FROM orders
GROUP BY order_status;
SHOW INDEX FROM customers;
