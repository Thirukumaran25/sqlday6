create database ECommerceOrder_db;
use ECommerceOrder_db;



CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100),
    email VARCHAR(100)
);


CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
    price DECIMAL(10,2)
);


CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);


CREATE TABLE order_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    discount DECIMAL(5,2) DEFAULT 0,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


CREATE TABLE order_audit (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    action VARCHAR(100),
    action_time DATETIME DEFAULT CURRENT_TIMESTAMP
);



CREATE OR REPLACE VIEW view_order_summary AS
SELECT 
    o.order_id,
    c.customer_name,
    ROUND(SUM(p.price * oi.quantity), 2) AS total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_id;



DELIMITER //

CREATE PROCEDURE place_order (
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE new_order_id INT;

    INSERT INTO orders (customer_id) VALUES (p_customer_id);
    SET new_order_id = LAST_INSERT_ID();

    INSERT INTO order_items (order_id, product_id, quantity, discount)
    VALUES (new_order_id, p_product_id, p_quantity, 0);
END //

DELIMITER ;



DELIMITER //

CREATE FUNCTION get_order_total(p_order_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);

    SELECT 
        SUM((p.price * oi.quantity) * (1 - oi.discount / 100))
    INTO total
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    WHERE oi.order_id = p_order_id;

    RETURN ROUND(total, 2);
END //

DELIMITER ;



DELIMITER //

CREATE TRIGGER after_order_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO order_audit (order_id, action)
    VALUES (NEW.order_id, 'New order placed');
END //

DELIMITER ;



CREATE OR REPLACE VIEW view_customer_info AS
SELECT customer_id, customer_name, email
FROM customers;



CREATE USER 'employee'@'%' IDENTIFIED BY 'readonly123';

GRANT SELECT ON your_db_name.view_customer_info TO 'employee'@'%';





