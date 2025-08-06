create database ECommerce_db;
use ECommerce_db;



CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);


CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(100),
    contact_email VARCHAR(100)
);



CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(150),
    description TEXT,
    price DECIMAL(10,2),
    category_id INT,
    supplier_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);


CREATE TABLE inventory (
    product_id INT PRIMARY KEY,
    stock_quantity INT,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    order_date DATE,
    customer_name VARCHAR(100)
);


CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


INSERT INTO categories (category_name) VALUES
('Electronics'), ('Home Appliances'), ('Books'), ('Toys');



INSERT INTO suppliers (supplier_name, contact_email) VALUES
('TechSupply Co', 'contact@techsupply.com'),
('HomeMakers Inc', 'info@homemakers.com'),
('ReadMore Books', 'support@readmore.com');



INSERT INTO products (product_name, description, price, category_id, supplier_id) VALUES
('Smartphone X', 'Latest model smartphone', 699.99, 1, 1),
('Washing Machine Pro', 'Energy-efficient washer', 499.00, 2, 2),
('Children Book Set', 'Educational books for kids', 39.99, 3, 3),
('Action Toy Car', 'Remote-controlled toy car', 29.99, 4, 2),
('Laptop Z', 'High-performance laptop', 999.99, 1, 1);



INSERT INTO inventory VALUES
(1, 100), (2, 50), (3, 200), (4, 150), (5, 80);


INSERT INTO orders (order_date, customer_name) VALUES
('2025-08-01', 'Alice'),
('2025-08-02', 'Bob'),
('2025-08-03', 'Charlie');



INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 699.99), 
(1, 3, 1, 39.99),   
(2, 2, 1, 499.00),  
(2, 4, 2, 29.99),  
(3, 1, 1, 699.99),  
(3, 5, 1, 999.99);  



CREATE INDEX idx_product_name ON products(product_name);
CREATE INDEX idx_category_id ON products(category_id);
CREATE INDEX idx_supplier_id ON products(supplier_id);




CREATE TABLE product_sales_summary (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(150),
    category_name VARCHAR(100),
    supplier_name VARCHAR(100),
    total_quantity_sold INT,
    total_revenue DECIMAL(15,2)
);



INSERT INTO product_sales_summary
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    s.supplier_name,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
JOIN suppliers s ON p.supplier_id = s.supplier_id
GROUP BY p.product_id;



EXPLAIN
SELECT * 
FROM products
WHERE product_name LIKE '%phone%'
  AND category_id = 1
  AND supplier_id = 1;



SELECT product_id, product_name
FROM products
WHERE product_id = (
    SELECT product_id
    FROM order_items
    GROUP BY product_id
    ORDER BY SUM(quantity) DESC
    LIMIT 1
);


EXPLAIN
SELECT p.product_name, c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id;



DROP INDEX idx_category_id ON products;

EXPLAIN
SELECT p.product_name, c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id;



SELECT 
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_ordered
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id
ORDER BY total_ordered DESC
LIMIT 10;

