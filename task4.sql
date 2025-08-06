create database UniversityCourse_db;
use UniversityCourse_db;



CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100) NOT NULL
);


CREATE TABLE faculty (
    faculty_id INT PRIMARY KEY AUTO_INCREMENT,
    faculty_name VARCHAR(100) NOT NULL,
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);


CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    student_name VARCHAR(100),
    enrollment_year INT,
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);


CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100),
    credit_hours INT,
    department_id INT,
    faculty_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id),
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id)
);


CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id INT,
    semester VARCHAR(20),
    grade CHAR(2),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);



CREATE INDEX idx_student_id ON enrollments(student_id);
CREATE INDEX idx_course_id ON enrollments(course_id);
CREATE INDEX idx_faculty_id ON courses(faculty_id);




INSERT INTO departments (department_name) VALUES
('Computer Science'), ('Mathematics'), ('Physics');


INSERT INTO faculty (faculty_name, department_id) VALUES
('Dr. Alice', 1),
('Dr. Bob', 2),
('Dr. Carol', 3);



INSERT INTO students (student_name, enrollment_year, department_id) VALUES
('John Doe', 2022, 1),
('Jane Smith', 2023, 2),
('Alan Turing', 2022, 1),
('Marie Curie', 2023, 3);


INSERT INTO courses (course_name, credit_hours, department_id, faculty_id) VALUES
('Data Structures', 3, 1, 1),
('Calculus I', 4, 2, 2),
('Quantum Physics', 3, 3, 3),
('Algorithms', 3, 1, 1),
('Linear Algebra', 3, 2, 2);



INSERT INTO enrollments (student_id, course_id, semester, grade) VALUES
(1, 1, 'Fall 2024', 'A'),
(1, 2, 'Fall 2024', 'B'),
(1, 4, 'Spring 2025', 'A'),
(2, 2, 'Fall 2024', 'A'),
(2, 5, 'Spring 2025', 'B'),
(3, 1, 'Fall 2024', 'A'),
(3, 4, 'Spring 2025', 'B'),
(3, 5, 'Spring 2025', 'A'),
(3, 3, 'Spring 2025', 'B');



EXPLAIN
SELECT 
    s.student_name,
    c.course_name,
    e.semester,
    e.grade
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id;



SELECT student_id, student_name
FROM students
WHERE student_id IN (
    SELECT student_id
    FROM enrollments
    GROUP BY student_id
    HAVING COUNT(course_id) > 3
);



CREATE VIEW student_performance_summary AS
SELECT 
    s.student_id,
    s.student_name,
    d.department_name,
    COUNT(e.course_id) AS total_courses,
    AVG(CASE
        WHEN e.grade = 'A' THEN 4.0
        WHEN e.grade = 'B' THEN 3.0
        WHEN e.grade = 'C' THEN 2.0
        WHEN e.grade = 'D' THEN 1.0
        ELSE 0
    END) AS GPA
FROM students s
JOIN departments d ON s.department_id = d.department_id
JOIN enrollments e ON s.student_id = e.student_id
GROUP BY s.student_id;




SELECT * FROM courses ORDER BY course_name ASC LIMIT 3 OFFSET 0;


SELECT * FROM courses ORDER BY course_name ASC LIMIT 3 OFFSET 3;


