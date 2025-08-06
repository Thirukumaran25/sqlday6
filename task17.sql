create database HotelBooking;
use HotelBooking;



CREATE TABLE guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_name VARCHAR(100),
    contact_info VARCHAR(100)
);


CREATE TABLE room_types (
    room_type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50),
    rate_per_night DECIMAL(10, 2)
);


CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_type_id INT,
    is_available BOOLEAN DEFAULT TRUE,
    is_under_maintenance BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (room_type_id) REFERENCES room_types(room_type_id)
);


INSERT INTO guests (guest_name, contact_info)
VALUES ('Alice', 'alice@email.com'), ('Bob', 'bob@email.com');


INSERT INTO room_types (type_name, rate_per_night)
VALUES ('Deluxe', 120.00), ('Standard', 80.00);


INSERT INTO rooms (room_type_id, is_available, is_under_maintenance)
VALUES (1, TRUE, FALSE), (2, TRUE, FALSE);




CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    total_cost DECIMAL(10, 2),
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);


CALL book_room(1, 1, '2025-08-10', '2025-08-13');

SELECT * FROM bookings;



CREATE OR REPLACE VIEW view_available_rooms AS
SELECT 
    r.room_id,
    rt.type_name,
    rt.rate_per_night
FROM rooms r
JOIN room_types rt ON r.room_type_id = rt.room_type_id
WHERE r.is_available = TRUE AND r.is_under_maintenance = FALSE;



DELIMITER //

CREATE FUNCTION calculate_stay_cost(
    p_room_id INT,
    p_check_in DATE,
    p_check_out DATE
) RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_rate DECIMAL(10,2);
    DECLARE v_days INT;

    SELECT rt.rate_per_night INTO v_rate
    FROM rooms r
    JOIN room_types rt ON r.room_type_id = rt.room_type_id
    WHERE r.room_id = p_room_id;

    SET v_days = DATEDIFF(p_check_out, p_check_in);

    RETURN v_rate * v_days;
END //

DELIMITER ;



DELIMITER //

CREATE PROCEDURE book_room (
    IN p_guest_id INT,
    IN p_room_id INT,
    IN p_check_in DATE,
    IN p_check_out DATE
)
BEGIN
    DECLARE v_cost DECIMAL(10,2);

    START TRANSACTION;

    IF (SELECT is_available FROM rooms WHERE room_id = p_room_id) = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room not available.';
    END IF;

    SET v_cost = calculate_stay_cost(p_room_id, p_check_in, p_check_out);

    INSERT INTO bookings (guest_id, room_id, check_in, check_out, total_cost)
    VALUES (p_guest_id, p_room_id, p_check_in, p_check_out, v_cost);

    COMMIT;
END //

DELIMITER ;



DELIMITER //

CREATE TRIGGER after_booking
AFTER INSERT ON bookings
FOR EACH ROW
BEGIN
    UPDATE rooms
    SET is_available = FALSE
    WHERE room_id = NEW.room_id;
END //

DELIMITER ;



CREATE USER 'receptionist'@'%' IDENTIFIED BY 'reception123';








