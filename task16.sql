create database GymMember_db;
use GymMember_db;



CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    contact_info VARCHAR(100),
    reward_points INT DEFAULT 0
);


CREATE TABLE sessions (
    session_id INT PRIMARY KEY AUTO_INCREMENT,
    session_name VARCHAR(100),
    trainer_id INT,
    session_date DATE
);



INSERT INTO members (name, contact_info)
VALUES ('Alice', 'alice@example.com'), ('Bob', 'bob@example.com');


INSERT INTO sessions (session_name, trainer_id, session_date)
VALUES 
('Yoga', 101, '2025-08-01'),
('HIIT', 102, '2025-08-02');




CREATE TABLE attendance (
    attendance_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT,
    session_id INT,
    attendance_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (session_id) REFERENCES sessions(session_id)
);



CALL log_attendance(1, 1);
CALL log_attendance(2, 2); 


CREATE OR REPLACE VIEW view_attendance_summary AS
SELECT 
    a.attendance_id,
    m.name AS member_name,
    s.session_name,
    s.session_date,
    a.attendance_date
FROM attendance a
JOIN members m ON a.member_id = m.member_id
JOIN sessions s ON a.session_id = s.session_id;




DELIMITER //

CREATE PROCEDURE log_attendance (
    IN p_member_id INT,
    IN p_session_id INT
)
BEGIN
    INSERT INTO attendance (member_id, session_id)
    VALUES (p_member_id, p_session_id);
END //

DELIMITER ;



DELIMITER //

CREATE FUNCTION get_monthly_visits(p_member_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE visit_count INT;

    SELECT COUNT(*) INTO visit_count
    FROM attendance
    WHERE member_id = p_member_id
      AND MONTH(attendance_date) = MONTH(CURRENT_DATE())
      AND YEAR(attendance_date) = YEAR(CURRENT_DATE());

    RETURN visit_count;
END //

DELIMITER ;




DELIMITER //

CREATE TRIGGER after_attendance
AFTER INSERT ON attendance
FOR EACH ROW
BEGIN
    UPDATE members
    SET reward_points = reward_points + 10
    WHERE member_id = NEW.member_id;
END //

DELIMITER ;



CREATE OR REPLACE VIEW view_active_members AS
SELECT 
    m.name AS member_name,
    COUNT(a.attendance_id) AS total_visits,
    m.reward_points
FROM members m
JOIN attendance a ON m.member_id = a.member_id
GROUP BY m.member_id
HAVING total_visits > 0;



SELECT get_monthly_visits(1) AS visits_for_alice;

SELECT * FROM view_attendance_summary;

SELECT * FROM view_active_members;




