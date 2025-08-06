create database GymMembership_db;
use GymMembership_db;



CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    member_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20)
);



CREATE TABLE trainers (
    trainer_id INT PRIMARY KEY AUTO_INCREMENT,
    trainer_name VARCHAR(100),
    specialization VARCHAR(100)
);


CREATE TABLE plans (
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(100),
    duration_months INT,
    price DECIMAL(10, 2)
);



CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT,
    plan_id INT,
    payment_date DATE,
    amount DECIMAL(10, 2),
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);


CREATE TABLE sessions (
    session_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT,
    trainer_id INT,
    session_date DATE,
    session_type VARCHAR(50),
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);


CREATE INDEX idx_session_date ON sessions(session_date);
CREATE INDEX idx_member_id ON sessions(member_id);
CREATE INDEX idx_trainer_id ON sessions(trainer_id);



INSERT INTO trainers (trainer_name, specialization) VALUES
('Alice Strong', 'Strength Training'),
('Bob Cardio', 'Cardio & HIIT'),
('Charlie Zen', 'Yoga');


INSERT INTO plans (plan_name, duration_months, price) VALUES
('Monthly Basic', 1, 50.00),
('Quarterly Standard', 3, 135.00),
('Annual Premium', 12, 480.00);


INSERT INTO members (member_name, email, phone) VALUES
('John Doe', 'john@example.com', '1234567890'),
('Jane Smith', 'jane@example.com', '2345678901'),
('Emily Clark', 'emily@example.com', '3456789012');


INSERT INTO payments (member_id, plan_id, payment_date, amount) VALUES
(1, 3, '2025-01-01', 480.00),
(2, 2, '2025-06-01', 135.00),
(3, 1, '2025-07-01', 50.00);


INSERT INTO sessions (member_id, trainer_id, session_date, session_type) VALUES
(1, 1, '2025-08-01', 'Strength'),
(1, 2, '2025-08-02', 'Cardio'),
(2, 2, '2025-08-02', 'Cardio'),
(3, 3, '2025-08-03', 'Yoga'),
(1, 1, '2025-08-04', 'Strength'),
(1, 1, '2025-08-05', 'Strength'),
(2, 1, '2025-08-05', 'Strength'),
(3, 2, '2025-08-06', 'Cardio');



EXPLAIN
SELECT 
    t.trainer_name,
    COUNT(s.session_id) AS total_sessions
FROM sessions s
JOIN trainers t ON s.trainer_id = t.trainer_id
GROUP BY s.trainer_id;



SELECT member_id, member_name
FROM members
WHERE member_id = (
    SELECT member_id
    FROM sessions
    GROUP BY member_id
    ORDER BY COUNT(session_id) DESC
    LIMIT 1
);


CREATE TABLE trainer_session_summary (
    trainer_id INT PRIMARY KEY,
    trainer_name VARCHAR(100),
    total_sessions INT,
    unique_members INT
);



INSERT INTO trainer_session_summary (trainer_id, trainer_name, total_sessions, unique_members)
SELECT 
    t.trainer_id,
    t.trainer_name,
    COUNT(s.session_id) AS total_sessions,
    COUNT(DISTINCT s.member_id) AS unique_members
FROM trainers t
LEFT JOIN sessions s ON t.trainer_id = s.trainer_id
GROUP BY t.trainer_id;



SELECT 
    m.member_id,
    m.member_name,
    COUNT(s.session_id) AS attendance_count
FROM members m
JOIN sessions s ON m.member_id = s.member_id
GROUP BY m.member_id
ORDER BY attendance_count DESC
LIMIT 5;


