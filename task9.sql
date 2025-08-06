create database MovieStreaming_db;
use MovieStreaming_db;



CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    user_name VARCHAR(100),
    email VARCHAR(100)
);


CREATE TABLE genres (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    genre_name VARCHAR(50)
);



CREATE TABLE movies (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100),
    genre_id INT,
    release_date DATE,
    duration_minutes INT,
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
);


CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    start_date DATE,
    end_date DATE,
    plan_type VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);



CREATE TABLE watch_history (
    watch_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    movie_id INT,
    watch_date DATE,
    watch_duration INT,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
);



CREATE INDEX idx_movie_id ON watch_history(movie_id);
CREATE INDEX idx_user_id ON watch_history(user_id);
CREATE INDEX idx_watch_date ON watch_history(watch_date);



INSERT INTO genres (genre_name) VALUES
('Action'), ('Drama'), ('Comedy'), ('Sci-Fi');


INSERT INTO movies (title, genre_id, release_date, duration_minutes) VALUES
('Inception', 4, '2010-07-16', 148),
('The Matrix', 4, '1999-03-31', 136),
('Titanic', 2, '1997-12-19', 195),
('Avengers', 1, '2012-05-04', 143);


INSERT INTO users (user_name, email) VALUES
('Alice', 'alice@example.com'),
('Bob', 'bob@example.com'),
('Carol', 'carol@example.com');



INSERT INTO subscriptions (user_id, start_date, end_date, plan_type) VALUES
(1, '2025-01-01', '2025-12-31', 'Premium'),
(2, '2025-03-01', '2025-09-01', 'Standard'),
(3, '2025-04-01', '2025-10-01', 'Basic');



INSERT INTO watch_history (user_id, movie_id, watch_date, watch_duration) VALUES
(1, 1, '2025-08-01', 120),
(1, 2, '2025-08-02', 130),
(2, 3, '2025-08-02', 195),
(2, 1, '2025-08-03', 110),
(3, 4, '2025-08-03', 143),
(1, 3, '2025-08-04', 190),
(1, 4, '2025-08-05', 140);



EXPLAIN
SELECT 
    u.user_name,
    SUM(w.watch_duration) AS total_watch_time
FROM watch_history w
JOIN users u ON w.user_id = u.user_id
GROUP BY w.user_id;



SELECT user_id, user_name
FROM users
WHERE user_id IN (
    SELECT user_id
    FROM watch_history
    WHERE watch_date BETWEEN '2025-07-28' AND '2025-08-03'
    GROUP BY user_id
    ORDER BY COUNT(movie_id) DESC
    LIMIT 1
);



CREATE TABLE user_engagement_report (
    user_id INT,
    user_name VARCHAR(100),
    month_year VARCHAR(10),
    total_movies_watched INT,
    total_minutes_watched INT,
    PRIMARY KEY (user_id, month_year)
);



INSERT INTO user_engagement_report (user_id, user_name, month_year, total_movies_watched, total_minutes_watched)
SELECT 
    u.user_id,
    u.user_name,
    DATE_FORMAT(w.watch_date, '%Y-%m') AS month_year,
    COUNT(w.movie_id) AS total_movies,
    SUM(w.watch_duration) AS total_minutes
FROM users u
JOIN watch_history w ON u.user_id = w.user_id
GROUP BY u.user_id, month_year;



SELECT 
    m.movie_id,
    m.title,
    COUNT(w.watch_id) AS views
FROM movies m
JOIN watch_history w ON m.movie_id = w.movie_id
GROUP BY m.movie_id
ORDER BY views DESC
LIMIT 10;


