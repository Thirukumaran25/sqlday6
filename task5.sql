create database HotelBooking_db;
use HotelBooking_db;



CREATE TABLE guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20)
);



CREATE TABLE room_types (
    room_type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50),
    price_per_night DECIMAL(10,2)
);



CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_number VARCHAR(10),
    room_type_id INT,
    FOREIGN KEY (room_type_id) REFERENCES room_types(room_type_id)
);



CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);



CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT,
    payment_date DATE,
    amount DECIMAL(10,2),
    payment_method VARCHAR(50),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);



CREATE INDEX idx_guest_id ON bookings(guest_id);
CREATE INDEX idx_check_in ON bookings(check_in);
CREATE INDEX idx_room_type_id ON rooms(room_type_id);



INSERT INTO room_types (type_name, price_per_night) VALUES
('Single', 100.00),
('Double', 150.00),
('Suite', 300.00);



INSERT INTO guests (guest_name, email, phone) VALUES
('Alice Johnson', 'alice@example.com', '1234567890'),
('Bob Smith', 'bob@example.com', '2345678901'),
('Carol White', 'carol@example.com', '3456789012');



INSERT INTO rooms (room_number, room_type_id) VALUES
('101', 1),
('102', 2),
('201', 3),
('202', 2);



INSERT INTO bookings (guest_id, room_id, check_in, check_out) VALUES
(1, 1, '2025-08-01', '2025-08-05'),
(2, 2, '2025-08-02', '2025-08-06'),
(3, 3, '2025-08-03', '2025-08-07'),
(1, 4, '2025-08-08', '2025-08-10');



INSERT INTO payments (booking_id, payment_date, amount, payment_method) VALUES
(1, '2025-08-01', 400.00, 'Credit Card'),
(2, '2025-08-02', 600.00, 'Cash'),
(3, '2025-08-03', 1200.00, 'Credit Card'),
(4, '2025-08-08', 300.00, 'Debit Card');



EXPLAIN
SELECT * 
FROM bookings 
WHERE guest_id = 1 
ORDER BY check_in DESC;



EXPLAIN
SELECT 
    g.guest_name,
    r.room_number,
    rt.type_name,
    b.check_in,
    b.check_out,
    p.amount
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
JOIN rooms r ON b.room_id = r.room_id
JOIN room_types rt ON r.room_type_id = rt.room_type_id
JOIN payments p ON b.booking_id = p.booking_id;



CREATE TABLE daily_revenue_report (
    report_date DATE,
    total_bookings INT,
    total_revenue DECIMAL(10,2),
    PRIMARY KEY (report_date)
);


INSERT INTO daily_revenue_report (report_date, total_bookings, total_revenue)
SELECT 
    payment_date,
    COUNT(p.booking_id),
    SUM(p.amount)
FROM payments p
GROUP BY payment_date;


SELECT * FROM daily_revenue_report ORDER BY report_date DESC;


SELECT 
    g.guest_id,
    g.guest_name,
    SUM(p.amount) AS total_spent
FROM payments p
JOIN bookings b ON p.booking_id = b.booking_id
JOIN guests g ON b.guest_id = g.guest_id
GROUP BY g.guest_id
ORDER BY total_spent DESC
LIMIT 10;



