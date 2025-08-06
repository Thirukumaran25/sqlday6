create database OnlineLearning_db;
use OnlineLearning_db;



CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    user_name VARCHAR(100),
    email VARCHAR(100)
);


CREATE TABLE instructors (
    instructor_id INT PRIMARY KEY AUTO_INCREMENT,
    instructor_name VARCHAR(100),
    email VARCHAR(100)
);


CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100),
    instructor_id INT,
    creation_date DATE,
    FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id)
);


CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    course_id INT,
    enrollment_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);


CREATE TABLE completions (
    completion_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    course_id INT,
    completion_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);



CREATE INDEX idx_course_id ON completions(course_id);
CREATE INDEX idx_user_id ON completions(user_id);
CREATE INDEX idx_completion_date ON completions(completion_date);



INSERT INTO instructors (instructor_name, email) VALUES
('Alice', 'alice@learn.com'),
('Bob', 'bob@learn.com');


INSERT INTO users (user_name, email) VALUES
('John Doe', 'john@example.com'),
('Jane Smith', 'jane@example.com'),
('Emily Clark', 'emily@example.com');


INSERT INTO courses (course_name, instructor_id, creation_date) VALUES
('SQL Basics', 1, '2024-01-01'),
('Python Programming', 2, '2024-02-01'),
('Data Science', 1, '2024-03-01'),
('Machine Learning', 2, '2024-04-01');



INSERT INTO enrollments (user_id, course_id, enrollment_date) VALUES
(1, 1, '2024-05-01'),
(1, 2, '2024-05-10'),
(1, 3, '2024-06-01'),
(2, 2, '2024-06-15'),
(2, 4, '2024-07-01'),
(3, 1, '2024-07-10');


INSERT INTO completions (user_id, course_id, completion_date) VALUES
(1, 1, '2024-05-20'),
(1, 2, '2024-06-01'),
(1, 3, '2024-07-01'),
(2, 2, '2024-07-15'),
(2, 4, '2024-08-01'),
(3, 1, '2024-07-20');



EXPLAIN
SELECT 
    u.user_name,
    c.course_name,
    comp.completion_date
FROM completions comp
JOIN users u ON comp.user_id = u.user_id
JOIN courses c ON comp.course_id = c.course_id
WHERE comp.completion_date BETWEEN '2024-06-01' AND '2024-08-01';



SELECT user_id, user_name
FROM users
WHERE user_id IN (
    SELECT user_id
    FROM completions
    GROUP BY user_id
    HAVING COUNT(course_id) > 3
);



CREATE TABLE course_leaderboard (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    completions_count INT
);



INSERT INTO course_leaderboard (course_id, course_name, completions_count)
SELECT 
    c.course_id,
    c.course_name,
    COUNT(comp.completion_id) AS completions_count
FROM courses c
LEFT JOIN completions comp ON c.course_id = comp.course_id
GROUP BY c.course_id;



SELECT * FROM course_leaderboard
ORDER BY completions_count DESC;


SELECT 
    c.course_id,
    c.course_name,
    COUNT(comp.completion_id) AS completions
FROM courses c
JOIN completions comp ON c.course_id = comp.course_id
GROUP BY c.course_id
ORDER BY completions DESC
LIMIT 5;


