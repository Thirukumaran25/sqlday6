create database UniversityResult_db;
use UniversityResult_db;



CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    student_name VARCHAR(100)
);


CREATE TABLE subjects (
    subject_id INT PRIMARY KEY AUTO_INCREMENT,
    subject_name VARCHAR(100),
    credits INT
);


CREATE TABLE grades (
    grade_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    subject_id INT,
    marks INT,
    evaluator_name VARCHAR(100),
    is_locked BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);


INSERT INTO students (student_name) VALUES ('Alice'), ('Bob');

INSERT INTO subjects (subject_name, credits) 
VALUES ('Math', 4), ('Physics', 3), ('Chemistry', 3);


INSERT INTO grades (student_id, subject_id, marks, evaluator_name, is_locked) 
VALUES 
(1, 1, 85, 'Prof. Newton', FALSE),
(1, 2, 92, 'Prof. Tesla', TRUE),
(1, 3, 78, 'Prof. Curie', TRUE),
(2, 1, 70, 'Prof. Newton', TRUE);




CREATE TABLE grade_audit (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    grade_id INT,
    old_marks INT,
    new_marks INT,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


CREATE OR REPLACE VIEW view_student_grades AS
SELECT 
    g.grade_id,
    s.student_name,
    sb.subject_name,
    g.marks
FROM grades g
JOIN students s ON g.student_id = s.student_id
JOIN subjects sb ON g.subject_id = sb.subject_id;



DELIMITER //

CREATE PROCEDURE update_grade (
    IN p_grade_id INT,
    IN p_new_marks INT
)
BEGIN
    DECLARE v_old_marks INT;

    IF (SELECT is_locked FROM grades WHERE grade_id = p_grade_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Grade is locked and cannot be updated.';
    END IF;

    SELECT marks INTO v_old_marks FROM grades WHERE grade_id = p_grade_id;
    UPDATE grades SET marks = p_new_marks WHERE grade_id = p_grade_id;
    INSERT INTO grade_audit (grade_id, old_marks, new_marks)
    VALUES (p_grade_id, v_old_marks, p_new_marks);
END //

DELIMITER ;




DELIMITER //

CREATE FUNCTION calculate_gpa(p_student_id INT)
RETURNS DECIMAL(4,2)
DETERMINISTIC
BEGIN
    DECLARE total_points INT DEFAULT 0;
    DECLARE total_credits INT DEFAULT 0;

    SELECT 
        SUM(
            CASE 
                WHEN marks >= 90 THEN 10 * sb.credits
                WHEN marks >= 80 THEN 9 * sb.credits
                WHEN marks >= 70 THEN 8 * sb.credits
                WHEN marks >= 60 THEN 7 * sb.credits
                WHEN marks >= 50 THEN 6 * sb.credits
                ELSE 0
            END
        ),
        SUM(sb.credits)
    INTO total_points, total_credits
    FROM grades g
    JOIN subjects sb ON g.subject_id = sb.subject_id
    WHERE g.student_id = p_student_id;

    IF total_credits = 0 THEN
        RETURN 0;
    ELSE
        RETURN ROUND(total_points / total_credits, 2);
    END IF;
END //

DELIMITER ;



DELIMITER //

CREATE TRIGGER before_update_grades
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.is_locked THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot update: grade is locked.';
    END IF;
END //

DELIMITER ;



CREATE OR REPLACE VIEW view_final_results AS
SELECT 
    s.student_name,
    sb.subject_name,
    g.marks
FROM grades g
JOIN students s ON g.student_id = s.student_id
JOIN subjects sb ON g.subject_id = sb.subject_id
WHERE g.is_locked = TRUE;



