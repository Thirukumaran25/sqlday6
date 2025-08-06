create database BankingSystem;
use BankingSystem;



CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    email VARCHAR(100)
);



CREATE TABLE accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    account_number VARCHAR(20) UNIQUE,
    balance DECIMAL(12,2) DEFAULT 0.00,
    is_fraud_flagged BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);



INSERT INTO customers (name, email)
VALUES ('Alice', 'alice@bank.com'), ('Bob', 'bob@bank.com');


INSERT INTO accounts (customer_id, account_number, balance)
VALUES (1, 'AC1001', 5000.00), (2, 'AC2001', 3000.00);



CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    from_account INT,
    to_account INT,
    amount DECIMAL(12,2),
    transaction_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (from_account) REFERENCES accounts(account_id),
    FOREIGN KEY (to_account) REFERENCES accounts(account_id)
);



CREATE OR REPLACE VIEW view_account_summary AS
SELECT 
    a.account_id,
    c.name AS customer_name,
    a.account_number,
    a.balance
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id
WHERE a.is_fraud_flagged = FALSE;



DELIMITER //

CREATE FUNCTION get_transaction_count(p_account_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE tx_count INT;

    SELECT COUNT(*) INTO tx_count
    FROM transactions
    WHERE from_account = p_account_id OR to_account = p_account_id;

    RETURN tx_count;
END //

DELIMITER ;




SELECT * FROM view_account_summary;

SELECT get_transaction_count(1);




DELIMITER //

CREATE TRIGGER before_transfer
BEFORE INSERT ON transactions
FOR EACH ROW
BEGIN
    DECLARE from_balance DECIMAL(12,2);

    SELECT balance INTO from_balance
    FROM accounts
    WHERE account_id = NEW.from_account;

    IF from_balance < NEW.amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer failed: insufficient funds.';
    END IF;
END //

DELIMITER ;




DELIMITER //

CREATE PROCEDURE transfer_funds (
    IN p_from_ac INT,
    IN p_to_ac INT,
    IN p_amount DECIMAL(12,2)
)
BEGIN
    START TRANSACTION;

    INSERT INTO transactions (from_account, to_account, amount)
    VALUES (p_from_ac, p_to_ac, p_amount);

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_from_ac;


    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_to_ac;

    COMMIT;
END //

DELIMITER ;



CREATE USER 'teller_user'@'%' IDENTIFIED BY 'secure123';




