create database HospitalManagement_db;
use HospitalManagement_db;



CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_name VARCHAR(100),
    date_of_birth DATE
);


CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_name VARCHAR(100),
    specialization VARCHAR(100),
    is_available BOOLEAN DEFAULT TRUE
);


CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    doctor_id INT,
    appointment_date DATETIME,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);


CREATE TABLE visits (
    visit_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    doctor_id INT,
    visit_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);



CREATE OR REPLACE VIEW view_patient_summary AS
SELECT 
    p.patient_id,
    p.patient_name,
    TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) AS age,
    (
        SELECT a.appointment_date
        FROM appointments a
        WHERE a.patient_id = p.patient_id
        ORDER BY a.appointment_date DESC
        LIMIT 1
    ) AS latest_appointment
FROM patients p;




DELIMITER //

CREATE PROCEDURE add_patient_visit (
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_appointment_date DATETIME,
    IN p_notes TEXT
)
BEGIN

    INSERT INTO appointments (patient_id, doctor_id, appointment_date)
    VALUES (p_patient_id, p_doctor_id, p_appointment_date);

    INSERT INTO visits (patient_id, doctor_id, visit_date, notes)
    VALUES (p_patient_id, p_doctor_id, p_appointment_date, p_notes);
END //

DELIMITER ;




DELIMITER //

CREATE FUNCTION get_doctor_schedule(d_id INT)
RETURNS TEXT
DETERMINISTIC
BEGIN
    DECLARE result TEXT DEFAULT '';
    DECLARE appt CURSOR FOR 
        SELECT DATE_FORMAT(appointment_date, '%Y-%m-%d %H:%i') 
        FROM appointments 
        WHERE doctor_id = d_id
        ORDER BY appointment_date;

    DECLARE done INT DEFAULT FALSE;
    DECLARE appt_time VARCHAR(50);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN appt;
    loop_appointments: LOOP
        FETCH appt INTO appt_time;
        IF done THEN 
            LEAVE loop_appointments;
        END IF;
        SET result = CONCAT(result, appt_time, '; ');
    END LOOP;
    CLOSE appt;

    RETURN result;
END //

DELIMITER ;



DELIMITER //

CREATE TRIGGER after_insert_appointment
AFTER INSERT ON appointments
FOR EACH ROW
BEGIN
    UPDATE doctors
    SET is_available = FALSE
    WHERE doctor_id = NEW.doctor_id;
END //

DELIMITER ;



CREATE USER 'readonly_user'@'%' IDENTIFIED BY 'readonly123';

GRANT SELECT ON hospital_db.view_patient_summary TO 'readonly_user'@'%';


