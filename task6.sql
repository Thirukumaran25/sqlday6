create database FlightReservation_db;
use FlightReservation_db;



CREATE TABLE airlines (
    airline_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_name VARCHAR(100) NOT NULL
);


CREATE TABLE airports (
    airport_id INT PRIMARY KEY AUTO_INCREMENT,
    airport_name VARCHAR(100),
    city VARCHAR(100),
    country VARCHAR(100)
);


CREATE TABLE flights (
    flight_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_id INT,
    flight_number VARCHAR(10),
    departure_airport INT,
    arrival_airport INT,
    flight_date DATE,
    departure_time TIME,
    arrival_time TIME,
    FOREIGN KEY (airline_id) REFERENCES airlines(airline_id),
    FOREIGN KEY (departure_airport) REFERENCES airports(airport_id),
    FOREIGN KEY (arrival_airport) REFERENCES airports(airport_id)
);


CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY AUTO_INCREMENT,
    passenger_name VARCHAR(100),
    passport_number VARCHAR(20)
);


CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    passenger_id INT,
    flight_id INT,
    booking_date DATE,
    seat_number VARCHAR(10),
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
);


CREATE INDEX idx_flight_date ON flights(flight_date);
CREATE INDEX idx_departure_airport ON flights(departure_airport);
CREATE INDEX idx_passenger_id ON bookings(passenger_id);




INSERT INTO airlines (airline_name) VALUES
('SkyJet'), ('FlyHigh'), ('Global Air');


INSERT INTO airports (airport_name, city, country) VALUES
('JFK International', 'New York', 'USA'),
('Heathrow', 'London', 'UK'),
('Changi', 'Singapore', 'Singapore');


INSERT INTO passengers (passenger_name, passport_number) VALUES
('Alice Johnson', 'P123456'),
('Bob Smith', 'P789012'),
('Charlie White', 'P345678');


INSERT INTO flights (airline_id, flight_number, departure_airport, arrival_airport, flight_date, departure_time, arrival_time) VALUES
(1, 'SJ101', 1, 2, '2025-08-08', '08:00:00', '16:00:00'),
(2, 'FH202', 2, 3, '2025-08-09', '10:00:00', '18:00:00'),
(3, 'GA303', 3, 1, '2025-08-10', '12:00:00', '20:00:00');


INSERT INTO bookings (passenger_id, flight_id, booking_date, seat_number) VALUES
(1, 1, '2025-08-01', '12A'),
(2, 1, '2025-08-02', '14B'),
(1, 2, '2025-08-03', '10C'),
(3, 3, '2025-08-04', '5D'),
(1, 3, '2025-08-05', '6A');



EXPLAIN
SELECT *
FROM flights
WHERE departure_airport = 1 AND flight_date = '2025-08-08';



SELECT passenger_id, passenger_name
FROM passengers
WHERE passenger_id = (
    SELECT passenger_id
    FROM bookings
    GROUP BY passenger_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);



CREATE TABLE frequent_flyer_report (
    passenger_id INT PRIMARY KEY,
    passenger_name VARCHAR(100),
    total_flights INT,
    last_flight_date DATE
);


INSERT INTO frequent_flyer_report (passenger_id, passenger_name, total_flights, last_flight_date)
SELECT 
    p.passenger_id,
    p.passenger_name,
    COUNT(b.flight_id) AS total_flights,
    MAX(f.flight_date) AS last_flight_date
FROM passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
JOIN flights f ON b.flight_id = f.flight_id
GROUP BY p.passenger_id;



SELECT *
FROM flights
WHERE flight_date > CURRENT_DATE
ORDER BY flight_date ASC
LIMIT 5;



