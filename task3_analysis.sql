-- Task 3: SQL for Data Analysis
-- Dataset: Ecommerce sample database | Compatible with SQLite 3.39+
-- Run from the project folder: sqlite3 ecommerce.db < sql/task3_analysis.sql

PRAGMA foreign_keys = ON;

DROP VIEW IF EXISTS customer_revenue;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name TEXT NOT NULL,
    city TEXT NOT NULL,
    signup_date TEXT NOT NULL
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL,
    price REAL NOT NULL CHECK (price >= 0),
    stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0)
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date TEXT NOT NULL,
    status TEXT NOT NULL,
    payment_method TEXT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price REAL NOT NULL CHECK (unit_price >= 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


-- Sample data (same records are also supplied as CSV files in /data)
INSERT INTO customers (customer_id, customer_name, city, signup_date) VALUES
(1,'Aarav Sharma','Hyderabad','2025-01-10'),
(2,'Diya Reddy','Bengaluru','2025-01-15'),
(3,'Kabir Mehta','Mumbai','2025-02-02'),
(4,'Ananya Rao','Hyderabad','2025-02-18'),
(5,'Ishaan Patel','Pune','2025-03-05'),
(6,'Meera Nair','Chennai','2025-03-20'),
(7,'Arjun Kumar','Delhi','2025-04-01'),
(8,'Sara Khan','Hyderabad','2025-04-12');

INSERT INTO products (product_id, product_name, category, price, stock_quantity) VALUES
(101,'Laptop','Electronics',65000,12),
(102,'Headphones','Electronics',2500,40),
(103,'Office Chair','Furniture',8500,18),
(104,'Desk Lamp','Home',1200,55),
(105,'Smartphone','Electronics',32000,20),
(106,'Water Bottle','Lifestyle',600,80);

INSERT INTO orders (order_id, customer_id, order_date, status, payment_method) VALUES
(1001,1,'2025-05-01','Delivered','UPI'),
(1002,2,'2025-05-03','Delivered','Card'),
(1003,1,'2025-05-10','Shipped','Card'),
(1004,3,'2025-05-12','Delivered','UPI'),
(1005,4,'2025-05-15','Cancelled','Net Banking'),
(1006,5,'2025-05-18','Delivered','UPI'),
(1007,6,'2025-05-20','Shipped','Card'),
(1008,2,'2025-05-25','Delivered','UPI'),
(1009,8,'2025-06-01','Delivered','Card'),
(1010,7,'2025-06-03','Delivered','UPI'),
(1011,4,'2025-06-08','Shipped','Net Banking');

INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price) VALUES
(1,1001,101,1,65000),(2,1001,102,1,2500),
(3,1002,105,1,32000),(4,1003,103,1,8500),
(5,1004,102,2,2500),(6,1004,104,1,1200),
(7,1005,106,2,600),(8,1006,103,2,8500),
(9,1007,104,2,1200),(10,1008,105,1,32000),
(11,1009,101,1,65000),(12,1010,106,3,600),
(13,1011,102,1,2500),(14,1011,104,1,1200);

-- 1. SELECT: inspect all customers
SELECT * FROM customers;

-- 2. WHERE: filter customers from Hyderabad
SELECT customer_id, customer_name, city
FROM customers
WHERE city = 'Hyderabad';

-- 3. ORDER BY: highest-priced products first
SELECT product_name, category, price
FROM products
ORDER BY price DESC;

-- 4. GROUP BY + aggregate functions: revenue by product category
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue,
       ROUND(AVG(oi.unit_price), 2) AS average_unit_price
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status <> 'Cancelled'
GROUP BY p.category
ORDER BY total_revenue DESC;

-- 5. INNER JOIN: orders with customer names
SELECT o.order_id, c.customer_name, o.order_date, o.status
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id;

-- 6. LEFT JOIN: include customers even if they have no orders
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS number_of_orders
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY number_of_orders DESC, c.customer_name;

-- 7. RIGHT JOIN: include all customers (SQLite 3.39+)
-- Equivalent LEFT JOIN is included above for older SQLite versions.
SELECT c.customer_name, o.order_id, o.status
FROM orders o
RIGHT JOIN customers c ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_id;

-- 8. Subquery: products priced above the overall average
SELECT product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- 9. Average revenue per customer (only non-cancelled orders)
SELECT ROUND(AVG(customer_total), 2) AS average_revenue_per_customer
FROM (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS customer_total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.customer_id
) AS customer_revenue_totals;

-- 10. View: customer-level revenue summary
CREATE VIEW customer_revenue AS
SELECT c.customer_id, c.customer_name, c.city,
       ROUND(COALESCE(SUM(
           CASE WHEN o.status <> 'Cancelled'
                THEN oi.quantity * oi.unit_price ELSE 0 END
       ), 0), 2) AS total_revenue
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name, c.city;

SELECT * FROM customer_revenue ORDER BY total_revenue DESC;

-- 11. Indexes: speed up common joins and filters
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status_date ON orders(status, order_date);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON order_items(product_id);

-- 12. Query plan: inspect whether indexes are considered
EXPLAIN QUERY PLAN
SELECT order_id, order_date, status
FROM orders
WHERE customer_id = 2;

-- 13. NULL handling example: replace missing city values in output
SELECT customer_id, customer_name, COALESCE(city, 'Unknown') AS city
FROM customers;
