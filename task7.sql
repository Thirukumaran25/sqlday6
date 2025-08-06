create database Banking_db;
use Banking_db;



CREATE TABLE branches (
    branch_id INT PRIMARY KEY AUTO_INCREMENT,
    branch_name VARCHAR(100),
    branch_city VARCHAR(100)
);


CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20)
);


CREATE TABLE accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    account_no VARCHAR(20) UNIQUE,
    customer_id INT,
    branch_id INT,
    account_type VARCHAR(20),
    opening_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);


CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_no VARCHAR(20),
    transaction_date DATETIME,
    amount DECIMAL(12,2),
    transaction_type ENUM('DEPOSIT', 'WITHDRAWAL'),
    description TEXT,
    FOREIGN KEY (account_no) REFERENCES accounts(account_no)
);



CREATE INDEX idx_account_no ON transactions(account_no);
CREATE INDEX idx_transaction_date ON transactions(transaction_date);
CREATE INDEX idx_branch_id ON accounts(branch_id);




INSERT INTO branches (branch_name, branch_city) VALUES
('Downtown Branch', 'New York'),
('Uptown Branch', 'Chicago');


INSERT INTO customers (customer_name, email, phone) VALUES
('Alice Smith', 'alice@example.com', '1234567890'),
('Bob Johnson', 'bob@example.com', '2345678901');


INSERT INTO accounts (account_no, customer_id, branch_id, account_type, opening_date) VALUES
('AC001', 1, 1, 'SAVINGS', '2022-01-01'),
('AC002', 2, 2, 'CURRENT', '2023-02-01');


INSERT INTO transactions (account_no, transaction_date, amount, transaction_type, description) VALUES
('AC001', '2025-08-01 10:00:00', 1000.00, 'DEPOSIT', 'Initial deposit'),
('AC001', '2025-08-02 12:00:00', 200.00, 'WITHDRAWAL', 'ATM withdrawal'),
('AC001', '2025-08-03 09:00:00', 500.00, 'DEPOSIT', 'Salary'),
('AC002', '2025-08-04 14:00:00', 1500.00, 'DEPOSIT', 'Check deposit'),
('AC001', '2025-08-05 11:00:00', 300.00, 'WITHDRAWAL', 'Online transfer'),
('AC002', '2025-08-06 10:30:00', 400.00, 'WITHDRAWAL', 'ATM withdrawal');



EXPLAIN
SELECT account_no, SUM(CASE 
    WHEN transaction_type = 'DEPOSIT' THEN amount 
    ELSE -amount 
END) AS balance
FROM transactions
WHERE account_no = 'AC001';



SELECT 
    t1.transaction_id,
    t1.account_no,
    t1.transaction_date,
    t1.amount,
    t1.transaction_type,
    (
        SELECT SUM(
            CASE 
                WHEN t2.transaction_type = 'DEPOSIT' THEN t2.amount 
                ELSE -t2.amount 
            END)
        FROM transactions t2
        WHERE t2.account_no = t1.account_no
          AND t2.transaction_date <= t1.transaction_date
    ) AS running_balance
FROM transactions t1
WHERE t1.account_no = 'AC001'
ORDER BY t1.transaction_date;



CREATE OR REPLACE VIEW account_statement_view AS
SELECT 
    t.transaction_id,
    t.transaction_date,
    a.account_no,
    c.customer_name,
    b.branch_name,
    t.transaction_type,
    t.amount,
    t.description
FROM transactions t
JOIN accounts a ON t.account_no = a.account_no
JOIN customers c ON a.customer_id = c.customer_id
JOIN branches b ON a.branch_id = b.branch_id;



SELECT *
FROM transactions
WHERE account_no = 'AC001'
ORDER BY transaction_date DESC
LIMIT 10;


