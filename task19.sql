create database MovieTicket;
use MovieTicket;



CREATE TABLE movies (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100),
    genre VARCHAR(50),
    duration_minutes INT
);


CREATE TABLE shows (
    show_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id INT,
    show_time DATETIME,
    screen_number INT,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
);


CREATE TABLE seats (
    seat_id INT PRIMARY KEY AUTO_INCREMENT,
    show_id INT,
    seat_number VARCHAR(10),
    is_booked BOOLEAN DEFAULT FALSE,
    is_on_hold BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (show_id) REFERENCES shows(show_id)
);



INSERT INTO movies (title, genre, duration_minutes)
VALUES ('Inception', 'Sci-Fi', 148), ('Interstellar', 'Sci-Fi', 169);


INSERT INTO shows (movie_id, show_time, screen_number)
VALUES (1, '2025-08-10 18:00:00', 1),
       (2, '2025-08-10 21:00:00', 2);


INSERT INTO seats (show_id, seat_number)
VALUES (1, 'A1'), (1, 'A2'), (1, 'A3'), (1, 'A4'), (1, 'A5');



CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    show_id INT,
    seat_id INT,
    user_name VARCHAR(100),
    booking_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (show_id) REFERENCES shows(show_id),
    FOREIGN KEY (seat_id) REFERENCES seats(seat_id)
);



CREATE OR REPLACE VIEW view_now_showing AS
SELECT 
    s.show_id,
    m.title AS movie_title,
    m.genre,
    s.show_time,
    s.screen_number
FROM shows s
JOIN movies m ON s.movie_id = m.movie_id
WHERE s.is_active = TRUE;



DELIMITER //

CREATE FUNCTION get_available_seats(p_show_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_count INT;
    SELECT COUNT(*) INTO v_count
    FROM seats
    WHERE show_id = p_show_id AND is_booked = FALSE AND is_on_hold = FALSE;
    RETURN v_count;
END //

DELIMITER ;

SELECT get_available_seats(1) AS available;



DELIMITER //

CREATE TRIGGER before_booking
BEFORE INSERT ON bookings
FOR EACH ROW
BEGIN
    DECLARE available INT;

    SELECT COUNT(*) INTO available
    FROM seats
    WHERE seat_id = NEW.seat_id AND is_booked = FALSE AND is_on_hold = FALSE;

    IF available = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot book: seat already booked or held.';
    END IF;
END //

DELIMITER ;



DELIMITER //

CREATE PROCEDURE book_ticket (
    IN p_show_id INT,
    IN p_seat_id INT,
    IN p_user_name VARCHAR(100)
)
BEGIN
    DECLARE seat_ok INT;

    SELECT COUNT(*) INTO seat_ok
    FROM seats
    WHERE seat_id = p_seat_id AND show_id = p_show_id AND is_booked = FALSE AND is_on_hold = FALSE;

    IF seat_ok = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seat is not available.';
    END IF;

    INSERT INTO bookings (show_id, seat_id, user_name)
    VALUES (p_show_id, p_seat_id, p_user_name);
    UPDATE seats
    SET is_booked = TRUE
    WHERE seat_id = p_seat_id;
END //

DELIMITER ;



CREATE USER 'public_user'@'%' IDENTIFIED BY 'user123';






