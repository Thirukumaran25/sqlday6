create database LibraryManagement_db;
use LibraryManagement_db;



CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    member_name VARCHAR(100)
);


CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200),
    author VARCHAR(100),
    supplier_name VARCHAR(100),
    purchase_price DECIMAL(10,2),
    is_available BOOLEAN DEFAULT TRUE
);



INSERT INTO members (member_name) VALUES ('Alice'), ('Bob');

INSERT INTO books (title, author, supplier_name, purchase_price, is_available)
VALUES 
('The Great Gatsby', 'F. Scott Fitzgerald', 'Pearson', 15.99, TRUE),
('1984', 'George Orwell', 'Oxford', 12.50, TRUE);




CREATE TABLE book_issues (
    issue_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT,
    member_id INT,
    issue_date DATE,
    return_due_date DATE,
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);


CALL issue_book(1, 2);


SELECT get_due_date(CURDATE()) AS due_date;

SELECT * FROM view_book_availability;


CREATE OR REPLACE VIEW view_book_availability AS
SELECT 
    book_id,
    title,
    author,
    is_available
FROM books;



DELIMITER //

CREATE FUNCTION get_due_date(p_issue_date DATE)
RETURNS DATE
DETERMINISTIC
BEGIN
    RETURN DATE_ADD(p_issue_date, INTERVAL 14 DAY);
END //

DELIMITER ;



DELIMITER //

CREATE PROCEDURE issue_book (
    IN p_member_id INT,
    IN p_book_id INT
)
BEGIN
    DECLARE v_due_date DATE;

    IF (SELECT is_available FROM books WHERE book_id = p_book_id) = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book is not available.';
    END IF;
    SET v_due_date = get_due_date(CURDATE());
    INSERT INTO book_issues (book_id, member_id, issue_date, return_due_date)
    VALUES (p_book_id, p_member_id, CURDATE(), v_due_date);
END //

DELIMITER ;



DELIMITER //

CREATE TRIGGER after_issue
AFTER INSERT ON book_issues
FOR EACH ROW
BEGIN
    UPDATE books
    SET is_available = FALSE
    WHERE book_id = NEW.book_id;
END //

DELIMITER ;



CREATE USER 'member_user'@'%' IDENTIFIED BY 'readonly123';

GRANT SELECT ON library_db.view_book_availability TO 'member_user'@'%';






