-- =========================
-- DATABASE
-- =========================
CREATE DATABASE IF NOT EXISTS hospital_db;
USE hospital_db;

-- =========================
-- MASTER TABLES
-- =========================

CREATE TABLE department (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE role (
    role_id INT PRIMARY KEY AUTO_INCREMENT,
    role_name VARCHAR(50) UNIQUE NOT NULL
);

-- =========================
-- USERS (AUTH SYSTEM)
-- =========================

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE,
    password_hash VARCHAR(255),
    role_id INT,
    FOREIGN KEY (role_id) REFERENCES role(role_id)
);

-- =========================
-- STAFF TABLES
-- =========================

CREATE TABLE doctor (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50),
    specialization VARCHAR(50),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES department(dept_id)
);

CREATE TABLE nurse (
    nurse_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES department(dept_id)
);

-- =========================
-- PATIENT TABLES
-- =========================

CREATE TABLE patient (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50),
    gender VARCHAR(10),
    phone VARCHAR(15)
);

CREATE TABLE patient_address (
    address_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    address TEXT,
    city VARCHAR(50),
    FOREIGN KEY (patient_id) REFERENCES patient(patient_id)
);

-- =========================
-- APPOINTMENT SYSTEM
-- =========================

CREATE TABLE appointment (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    doctor_id INT,
    appointment_date DATETIME,
    status VARCHAR(20),
    FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctor(doctor_id)
);

-- =========================
-- VISITS & TREATMENT
-- =========================

CREATE TABLE visit (
    visit_id INT PRIMARY KEY AUTO_INCREMENT,
    appointment_id INT,
    diagnosis TEXT,
    visit_date DATETIME,
    FOREIGN KEY (appointment_id) REFERENCES appointment(appointment_id)
);

CREATE TABLE treatment (
    treatment_id INT PRIMARY KEY AUTO_INCREMENT,
    treatment_name VARCHAR(100),
    cost DECIMAL(10,2)
);

CREATE TABLE visit_treatment (
    visit_id INT,
    treatment_id INT,
    PRIMARY KEY (visit_id, treatment_id),
    FOREIGN KEY (visit_id) REFERENCES visit(visit_id),
    FOREIGN KEY (treatment_id) REFERENCES treatment(treatment_id)
);

-- =========================
-- MEDICINE & PRESCRIPTION
-- =========================

CREATE TABLE medicine (
    medicine_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_name VARCHAR(100),
    price DECIMAL(10,2)
);

CREATE TABLE prescription (
    prescription_id INT PRIMARY KEY AUTO_INCREMENT,
    visit_id INT,
    FOREIGN KEY (visit_id) REFERENCES visit(visit_id)
);

CREATE TABLE prescription_item (
    prescription_id INT,
    medicine_id INT,
    dosage VARCHAR(50),
    PRIMARY KEY (prescription_id, medicine_id),
    FOREIGN KEY (prescription_id) REFERENCES prescription(prescription_id),
    FOREIGN KEY (medicine_id) REFERENCES medicine(medicine_id)
);

-- =========================
-- BILLING SYSTEM
-- =========================

CREATE TABLE bill (
    bill_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    visit_id INT,
    total_amount DECIMAL(10,2),
    bill_date DATETIME,
    FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
    FOREIGN KEY (visit_id) REFERENCES visit(visit_id)
);

CREATE TABLE bill_item (
    bill_item_id INT PRIMARY KEY AUTO_INCREMENT,
    bill_id INT,
    item_type VARCHAR(50), -- medicine/treatment
    item_id INT,
    amount DECIMAL(10,2),
    FOREIGN KEY (bill_id) REFERENCES bill(bill_id)
);

-- =========================
-- INVENTORY SYSTEM
-- =========================

CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT,
    quantity INT,
    FOREIGN KEY (medicine_id) REFERENCES medicine(medicine_id)
);

-- =========================
-- SAMPLE DATA
-- =========================

INSERT INTO department (dept_name) VALUES ('Cardiology'), ('Neurology');

INSERT INTO role (role_name) VALUES ('Admin'), ('Doctor'), ('Staff');

INSERT INTO users (username, password_hash, role_id)
VALUES ('admin', 'hashed_pwd', 1);

INSERT INTO doctor (name, specialization, dept_id)
VALUES ('Dr. Mehta', 'Cardiologist', 1);

INSERT INTO patient (name, gender, phone)
VALUES ('Rahul', 'Male', '9876543210');

INSERT INTO appointment (patient_id, doctor_id, appointment_date, status)
VALUES (1, 1, NOW(), 'Completed');

INSERT INTO visit (appointment_id, diagnosis, visit_date)
VALUES (1, 'Heart issue', NOW());

INSERT INTO treatment (treatment_name, cost)
VALUES ('ECG', 1500);

INSERT INTO visit_treatment VALUES (1, 1);

INSERT INTO medicine (medicine_name, price)
VALUES ('Aspirin', 100);

INSERT INTO prescription (visit_id) VALUES (1);

INSERT INTO prescription_item VALUES (1, 1, '1 per day');

INSERT INTO bill (patient_id, visit_id, total_amount, bill_date)
VALUES (1, 1, 1600, NOW());

INSERT INTO bill_item (bill_id, item_type, item_id, amount)
VALUES (1, 'treatment', 1, 1500),
       (1, 'medicine', 1, 100);

INSERT INTO inventory (medicine_id, quantity)
VALUES (1, 50);

-- =========================
-- COMPLEX QUERIES
-- =========================

-- 1. Full patient treatment history
SELECT p.name, v.diagnosis, t.treatment_name
FROM patient p
JOIN appointment a ON p.patient_id = a.patient_id
JOIN visit v ON a.appointment_id = v.appointment_id
JOIN visit_treatment vt ON v.visit_id = vt.visit_id
JOIN treatment t ON vt.treatment_id = t.treatment_id;

-- 2. Total revenue per department
SELECT d.dept_name, SUM(b.total_amount) AS revenue
FROM bill b
JOIN visit v ON b.visit_id = v.visit_id
JOIN appointment a ON v.appointment_id = a.appointment_id
JOIN doctor doc ON a.doctor_id = doc.doctor_id
JOIN department d ON doc.dept_id = d.dept_id
GROUP BY d.dept_name;

-- 3. Most prescribed medicines
SELECT m.medicine_name, COUNT(*) AS times_prescribed
FROM prescription_item pi
JOIN medicine m ON pi.medicine_id = m.medicine_id
GROUP BY m.medicine_name
ORDER BY times_prescribed DESC;

-- 4. Doctor workload
SELECT doc.name, COUNT(a.appointment_id) AS total_appointments
FROM doctor doc
LEFT JOIN appointment a ON doc.doctor_id = a.doctor_id
GROUP BY doc.name;