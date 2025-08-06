create database OnlineFood_db;
use OnlineFood_db;



CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100),
    address TEXT
);



CREATE TABLE menu_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    item_name VARCHAR(100),
    price DECIMAL(8,2),
    supplier_cost DECIMAL(8,2) 
);


CREATE TABLE inventory (
    item_id INT PRIMARY KEY,
    stock INT,
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);


CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);


CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    item_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);


CREATE TABLE delivery_queue (
    delivery_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    status VARCHAR(50) DEFAULT 'Queued',
    eta_minutes INT DEFAULT 30,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);



INSERT INTO customers (customer_name, address) 
VALUES ('Alice', '123 Main St'), ('Bob', '456 Oak St');


INSERT INTO menu_items (item_name, price, supplier_cost) 
VALUES ('Burger', 5.99, 2.00), ('Pizza', 8.99, 3.50);


INSERT INTO inventory (item_id, stock) VALUES (1, 50), (2, 30);


CALL place_food_order(1, 1, 2); 



CREATE OR REPLACE VIEW view_menu_items AS
SELECT 
    item_id,
    item_name,
    price
FROM menu_items;


DELIMITER //

CREATE PROCEDURE place_food_order (
    IN p_customer_id INT,
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_order_id INT;
    DECLARE v_price DECIMAL(8,2);
    DECLARE v_total DECIMAL(8,2);

    INSERT INTO orders (customer_id) VALUES (p_customer_id);
    SET v_order_id = LAST_INSERT_ID();

    INSERT INTO order_items (order_id, item_id, quantity) 
    VALUES (v_order_id, p_item_id, p_quantity);

    UPDATE inventory
    SET stock = stock - p_quantity
    WHERE item_id = p_item_id;

    SELECT price INTO v_price FROM menu_items WHERE item_id = p_item_id;
    SET v_total = v_price * p_quantity;

    SELECT 
        v_order_id AS order_id,
        p_item_id AS item_id,
        v_price AS unit_price,
        p_quantity AS quantity,
        v_total AS total_price;
END //

DELIMITER ;



DELIMITER //

CREATE FUNCTION get_delivery_eta(p_order_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_eta INT;

    SELECT eta_minutes INTO v_eta
    FROM delivery_queue
    WHERE order_id = p_order_id;

    RETURN IFNULL(v_eta, 0);
END //

DELIMITER ;



DELIMITER //

CREATE TRIGGER after_order_placed
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO delivery_queue (order_id, status, eta_minutes)
    VALUES (NEW.order_id, 'Queued', 30);
END //

DELIMITER ;



SELECT * FROM menu_items;

SELECT * FROM view_menu_items;



