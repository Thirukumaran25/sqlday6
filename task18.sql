create database Flight;
use Flight;



CREATE TABLE airlines (
    airline_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_name VARCHAR(100)
);


CREATE TABLE airports (
    airport_id INT PRIMARY KEY AUTO_INCREMENT,
    airport_name VARCHAR(100),
    city VARCHAR(100)
);


CREATE TABLE flights (
    flight_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_id INT,
    flight_number VARCHAR(20),
    departure_airport INT,
    arrival_airport INT,
    departure_time DATETIME,
    arrival_time DATETIME,
    internal_notes TEXT, -- to be hidden
    FOREIGN KEY (airline_id) REFERENCES airlines(airline_id),
    FOREIGN KEY (departure_airport) REFERENCES airports(airport_id),
    FOREIGN KEY (arrival_airport) REFERENCES airports(airport_id)
);


CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    contact_info VARCHAR(100)
);


INSERT INTO airlines (airline_name) VALUES ('SkyAir'), ('FlyHigh');


INSERT INTO airports (airport_name, city) 
VALUES ('JFK International', 'New York'),
       ('LAX Airport', 'Los Angeles');


INSERT INTO flights (
    airline_id, flight_number, departure_airport, arrival_airport, 
    departure_time, arrival_time, internal_notes
)
VALUES (
    1, 'SA123', 1, 2, '2025-08-10 08:00:00', '2025-08-10 11:00:00', 'Crew change needed'
);


INSERT INTO passengers (name, contact_info) 
VALUES ('Alice', 'alice@example.com'), ('Bob', 'bob@example.com');


CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    flight_id INT,
    passenger_id INT,
    booking_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    pnr VARCHAR(10),
    status ENUM('Booked', 'CheckedIn', 'Boarded') DEFAULT 'Booked',
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id),
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id)
);



CREATE TABLE checkins (
    checkin_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT,
    checkin_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);



CREATE OR REPLACE VIEW view_flight_schedule AS
SELECT 
    f.flight_id,
    a.airline_name,
    f.flight_number,
    dep.airport_name AS departure_airport,
    arr.airport_name AS arrival_airport,
    f.departure_time,
    f.arrival_time
FROM flights f
JOIN airlines a ON f.airline_id = a.airline_id
JOIN airports dep ON f.departure_airport = dep.airport_id
JOIN airports arr ON f.arrival_airport = arr.airport_id;



DELIMITER //

CREATE FUNCTION get_passenger_count(p_flight_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_count INT;
    SELECT COUNT(*) INTO v_count
    FROM bookings
    WHERE flight_id = p_flight_id;
    RETURN v_count;
END //

DELIMITER ;




DELIMITER //

CREATE PROCEDURE book_flight (
    IN p_flight_id INT,
    IN p_passenger_id INT,
    OUT p_pnr VARCHAR(10)
)
BEGIN
    DECLARE v_pnr VARCHAR(10);

    SET v_pnr = CONCAT(
        CHAR(FLOOR(65 + (RAND() * 26))), CHAR(FLOOR(65 + (RAND() * 26))),
        FLOOR(1000 + (RAND() * 9000)),
        CHAR(FLOOR(65 + (RAND() * 26)))
    );

    INSERT INTO bookings (flight_id, passenger_id, pnr)
    VALUES (p_flight_id, p_passenger_id, v_pnr);

    SET p_pnr = v_pnr;
END //

DELIMITER ;



DELIMITER //

CREATE TRIGGER after_checkin
AFTER INSERT ON checkins
FOR EACH ROW
BEGIN
    UPDATE bookings
    SET status = 'Boarded'
    WHERE booking_id = NEW.booking_id;
END //

DELIMITER ;



CREATE OR REPLACE VIEW view_customer_flights AS
SELECT 
    b.pnr,
    p.name AS passenger_name,
    f.flight_number,
    a.airline_name,
    dep.airport_name AS from_airport,
    arr.airport_name AS to_airport,
    f.departure_time,
    f.arrival_time,
    b.status
FROM bookings b
JOIN passengers p ON b.passenger_id = p.passenger_id
JOIN flights f ON b.flight_id = f.flight_id
JOIN airlines a ON f.airline_id = a.airline_id
JOIN airports dep ON f.departure_airport = dep.airport_id
JOIN airports arr ON f.arrival_airport = arr.airport_id;




INSERT INTO checkins (booking_id) VALUES (1);

SELECT * FROM bookings WHERE booking_id = 1;




