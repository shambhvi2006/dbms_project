-- ============================================
-- Community Health Monitoring & Appointment Management System
-- Database Schema
-- ============================================

-- Drop VIEW if exists
DROP VIEW IF EXISTS PatientVitals;

-- Drop procedures and triggers if they exist
DROP PROCEDURE IF EXISTS proc_book_appointment;
DROP PROCEDURE IF EXISTS proc_cancel_appointment;
DROP PROCEDURE IF EXISTS proc_generate_health_summary;
DROP TRIGGER IF EXISTS trg_high_vitals;

-- Drop tables in reverse dependency order
DROP TABLE IF EXISTS HEALTH_SUMMARY;
DROP TABLE IF EXISTS ALERTS;
DROP TABLE IF EXISTS HEALTH_RECORD;
DROP TABLE IF EXISTS APPOINTMENT;
DROP TABLE IF EXISTS DOCTOR;
DROP TABLE IF EXISTS PATIENT;

-- ============================================
-- Table Definitions
-- ============================================

CREATE TABLE PATIENT (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL,
    phone VARCHAR(20),
    address VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE DOCTOR (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    specialty VARCHAR(50),
    phone VARCHAR(20),
    available BOOLEAN DEFAULT TRUE
);

CREATE TABLE APPOINTMENT (
    appt_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    appt_date DATE,
    appt_time TIME,
    status ENUM('scheduled', 'completed', 'cancelled') DEFAULT 'scheduled'
);

CREATE TABLE HEALTH_RECORD (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    vitals_bp INT,
    vitals_glucose FLOAT,
    record_date DATE,
    notes TEXT
);

CREATE TABLE ALERTS (
    alert_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    message VARCHAR(300),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE HEALTH_SUMMARY (
    summary_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    patient_name VARCHAR(100),
    avg_bp DECIMAL(10,2),
    avg_glucose DECIMAL(10,2),
    total_records INT,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- Foreign Key Constraints (ALTER TABLE)
-- ============================================

ALTER TABLE APPOINTMENT ADD CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id) REFERENCES PATIENT(patient_id);
ALTER TABLE APPOINTMENT ADD CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id) REFERENCES DOCTOR(doctor_id);
ALTER TABLE HEALTH_RECORD ADD CONSTRAINT fk_hr_patient FOREIGN KEY (patient_id) REFERENCES PATIENT(patient_id);
ALTER TABLE ALERTS ADD CONSTRAINT fk_alert_patient FOREIGN KEY (patient_id) REFERENCES PATIENT(patient_id);

-- ============================================
-- VIEW: PatientVitals
-- ============================================

CREATE VIEW PatientVitals AS
SELECT 
    p.patient_id,
    p.name,
    ROUND(AVG(h.vitals_bp), 1) AS avg_bp,
    ROUND(AVG(h.vitals_glucose), 1) AS avg_glucose,
    COUNT(h.record_id) AS total_records
FROM PATIENT p
JOIN HEALTH_RECORD h ON p.patient_id = h.patient_id
GROUP BY p.patient_id, p.name;

-- ============================================
-- TRIGGER: Trigger_High_Vitals
-- ============================================

DELIMITER //

CREATE TRIGGER trg_high_vitals
AFTER INSERT ON HEALTH_RECORD
FOR EACH ROW
BEGIN
    IF NEW.vitals_bp > 140 THEN
        INSERT INTO ALERTS (patient_id, message)
        VALUES (NEW.patient_id, CONCAT('High BP: ', NEW.vitals_bp, ' mmHg exceeds threshold'));
    END IF;
    IF NEW.vitals_glucose > 200 THEN
        INSERT INTO ALERTS (patient_id, message)
        VALUES (NEW.patient_id, CONCAT('High Glucose: ', NEW.vitals_glucose, ' mg/dL exceeds threshold'));
    END IF;
END //

DELIMITER ;

-- ============================================
-- STORED PROCEDURE: proc_book_appointment
-- ============================================

DELIMITER //

CREATE PROCEDURE proc_book_appointment(
    IN p_id INT,
    IN d_id INT,
    IN p_date DATE,
    IN p_time TIME
)
BEGIN
    DECLARE conflict INT DEFAULT 0;

    SELECT COUNT(*) INTO conflict
    FROM APPOINTMENT
    WHERE doctor_id = d_id
      AND appt_date = p_date
      AND appt_time = p_time
      AND status = 'scheduled';

    IF conflict > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Slot already booked';
    ELSE
        START TRANSACTION;
        INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status)
        VALUES (p_id, d_id, p_date, p_time, 'scheduled');
        COMMIT;
    END IF;
END //

DELIMITER ;

-- ============================================
-- STORED PROCEDURE: proc_cancel_appointment
-- ============================================

DELIMITER //

CREATE PROCEDURE proc_cancel_appointment(
    IN a_id INT
)
BEGIN
    DECLARE appt_exists INT DEFAULT 0;

    SELECT COUNT(*) INTO appt_exists
    FROM APPOINTMENT
    WHERE appt_id = a_id;

    IF appt_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Appointment not found';
    ELSE
        UPDATE APPOINTMENT SET status = 'cancelled' WHERE appt_id = a_id;
    END IF;
END //

DELIMITER ;

-- ============================================
-- STORED PROCEDURE: proc_generate_health_summary
-- ============================================

DELIMITER //

CREATE PROCEDURE proc_generate_health_summary()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_patient_id INT;
    DECLARE v_patient_name VARCHAR(100);
    DECLARE v_avg_bp DECIMAL(10,2);
    DECLARE v_avg_glucose DECIMAL(10,2);
    DECLARE v_total_records INT;

    DECLARE patient_cursor CURSOR FOR
        SELECT patient_id, name FROM PATIENT;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN patient_cursor;

    read_loop: LOOP
        FETCH patient_cursor INTO v_patient_id, v_patient_name;
        IF done THEN
            LEAVE read_loop;
        END IF;

        SELECT AVG(vitals_bp), AVG(vitals_glucose), COUNT(*)
        INTO v_avg_bp, v_avg_glucose, v_total_records
        FROM HEALTH_RECORD
        WHERE patient_id = v_patient_id;

        INSERT INTO HEALTH_SUMMARY (patient_id, patient_name, avg_bp, avg_glucose, total_records)
        VALUES (v_patient_id, v_patient_name, v_avg_bp, v_avg_glucose, v_total_records);
    END LOOP;

    CLOSE patient_cursor;
END //

DELIMITER ;
