create database hospital_db;
use hospital_db;



CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100) NOT NULL
);


CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);



CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender CHAR(1)
);



CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    doctor_id INT,
    appointment_date DATETIME,
    reason TEXT,
    diagnosis TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);



CREATE TABLE medications (
    medication_id INT PRIMARY KEY AUTO_INCREMENT,
    appointment_id INT,
    medicine_name VARCHAR(100),
    dosage VARCHAR(50),
    duration_days INT,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);


CREATE INDEX idx_appointment_date ON appointments(appointment_date);
CREATE INDEX idx_patient_id ON appointments(patient_id);
CREATE INDEX idx_doctor_id ON appointments(doctor_id);




INSERT INTO departments (department_name) VALUES
('Cardiology'), ('Neurology'), ('Pediatrics');


INSERT INTO doctors (doctor_name, specialization, department_id) VALUES
('Dr. Smith', 'Cardiologist', 1),
('Dr. Alice', 'Neurologist', 2),
('Dr. John', 'Pediatrician', 3);


INSERT INTO patients (patient_name, date_of_birth, gender) VALUES
('Alice Johnson', '1985-04-23', 'F'),
('Bob Smith', '1990-06-12', 'M'),
('Charlie Green', '2001-01-01', 'M');


INSERT INTO appointments (patient_id, doctor_id, appointment_date, reason, diagnosis) VALUES
(1, 1, '2025-08-01 09:00:00', 'Chest pain', 'Angina'),
(2, 2, '2025-08-01 10:00:00', 'Headache', 'Migraine'),
(1, 1, '2025-08-02 09:30:00', 'Follow-up', 'Stable'),
(3, 3, '2025-08-03 11:00:00', 'Fever', 'Viral infection'),
(1, 1, '2025-08-05 08:30:00', 'Checkup', 'Normal');


INSERT INTO medications (appointment_id, medicine_name, dosage, duration_days) VALUES
(1, 'Aspirin', '75mg', 30),
(2, 'Sumatriptan', '50mg', 10),
(4, 'Paracetamol', '500mg', 5);




EXPLAIN
SELECT *
FROM appointments
WHERE patient_id = 1
ORDER BY appointment_date DESC;




SELECT patient_id, patient_name
FROM patients
WHERE patient_id = (
    SELECT patient_id
    FROM appointments
    GROUP BY patient_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);



CREATE OR REPLACE VIEW dashboard_appointments_summary AS
SELECT 
    a.appointment_id,
    a.appointment_date,
    p.patient_name,
    d.doctor_name,
    dept.department_name,
    a.reason,
    a.diagnosis
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN departments dept ON d.department_id = dept.department_id;



SELECT * FROM dashboard_appointments_summary ORDER BY appointment_date DESC;


SELECT *
FROM appointments
WHERE patient_id = 1
ORDER BY appointment_date DESC
LIMIT 5;


