-- ============================================
-- Community Health Monitoring & Appointment Management System
-- Seed Data
-- Execute after schema.sql
-- ============================================

-- ============================================
-- Patient Records (10 patients)
-- ============================================

INSERT INTO PATIENT (name, age, phone, address) VALUES ('Alice Johnson', 34, '555-0101', '123 Maple St, Springfield');
INSERT INTO PATIENT (name, age, phone, address) VALUES ('Bob Martinez', 45, '555-0102', '456 Oak Ave, Riverside');
INSERT INTO PATIENT (name, age, phone, address) VALUES ('Carol Williams', 28, '555-0103', '789 Pine Rd, Lakewood');
INSERT INTO PATIENT (name, age, phone, address) VALUES ('David Chen', 62, '555-0104', '321 Elm Blvd, Fairview');
INSERT INTO PATIENT (name, age, phone, address) VALUES ('Eva Thompson', 51, '555-0105', '654 Cedar Ln, Hillcrest');
INSERT INTO PATIENT (name, age, phone, address) VALUES ('Frank Okafor', 73, '555-0106', '987 Birch Dr, Westfield');
INSERT INTO PATIENT (name, age, phone, address) VALUES ('Grace Kim', 19, '555-0107', '147 Walnut St, Eastdale');
INSERT INTO PATIENT (name, age, phone, address) VALUES ('Henry Patel', 41, '555-0108', '258 Spruce Ave, Northview');
INSERT INTO PATIENT (name, age, phone, address) VALUES ('Irene Davis', 56, '555-0109', '369 Ash Ct, Southport');
INSERT INTO PATIENT (name, age, phone, address) VALUES ('James Wilson', 80, '555-0110', '480 Poplar Way, Greendale');

-- ============================================
-- Doctor Records (5 doctors, at least 1 unavailable)
-- ============================================

INSERT INTO DOCTOR (name, specialty, phone, available) VALUES ('Dr. Sarah Lee', 'Cardiology', '555-0201', TRUE);
INSERT INTO DOCTOR (name, specialty, phone, available) VALUES ('Dr. Michael Brown', 'General Medicine', '555-0202', TRUE);
INSERT INTO DOCTOR (name, specialty, phone, available) VALUES ('Dr. Priya Sharma', 'Pediatrics', '555-0203', TRUE);
INSERT INTO DOCTOR (name, specialty, phone, available) VALUES ('Dr. James Carter', 'Orthopedics', '555-0204', FALSE);
INSERT INTO DOCTOR (name, specialty, phone, available) VALUES ('Dr. Linda Nguyen', 'Dermatology', '555-0205', TRUE);

-- ============================================
-- Appointment Records (20 appointments)
-- Mix of past and future dates around 2025-2026
-- Mix of statuses: scheduled, completed, cancelled
-- ============================================

INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (1, 1, '2025-01-15', '09:00:00', 'completed');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (2, 2, '2025-02-10', '10:30:00', 'completed');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (3, 3, '2025-03-05', '11:00:00', 'completed');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (4, 1, '2025-03-20', '14:00:00', 'completed');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (5, 4, '2025-04-12', '09:30:00', 'cancelled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (6, 5, '2025-05-08', '15:00:00', 'completed');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (7, 2, '2025-06-18', '10:00:00', 'completed');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (8, 3, '2025-07-22', '13:30:00', 'cancelled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (9, 1, '2025-08-14', '11:30:00', 'completed');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (10, 4, '2025-09-03', '16:00:00', 'completed');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (1, 2, '2025-10-10', '09:00:00', 'scheduled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (2, 5, '2025-11-15', '14:30:00', 'scheduled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (3, 1, '2025-12-01', '10:00:00', 'scheduled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (4, 3, '2026-01-08', '11:00:00', 'scheduled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (5, 2, '2026-02-14', '15:30:00', 'scheduled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (6, 4, '2026-03-20', '09:00:00', 'scheduled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (7, 5, '2026-04-05', '13:00:00', 'scheduled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (8, 1, '2026-05-12', '10:30:00', 'scheduled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (9, 3, '2026-06-18', '14:00:00', 'cancelled');
INSERT INTO APPOINTMENT (patient_id, doctor_id, appt_date, appt_time, status) VALUES (10, 2, '2026-07-25', '16:30:00', 'scheduled');

-- ============================================
-- Health Records (15 records)
-- At least 2 with vitals_bp > 140 (triggers high BP alert)
-- At least 2 with vitals_glucose > 200 (triggers high glucose alert)
-- At least 1 with BOTH vitals_bp > 140 AND vitals_glucose > 200
-- ============================================

-- Normal vitals
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (1, 120, 95.0, '2025-01-15', 'Routine checkup, all vitals normal');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (2, 118, 102.5, '2025-02-10', 'Annual physical, healthy');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (3, 110, 88.0, '2025-03-05', 'Follow-up visit, vitals stable');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (4, 130, 110.0, '2025-03-20', 'Slightly elevated BP, monitoring');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (5, 125, 98.0, '2025-04-12', 'Post-exercise reading');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (7, 115, 92.0, '2025-06-18', 'Young patient, excellent vitals');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (8, 128, 105.0, '2025-07-22', 'Routine visit, within normal range');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (9, 135, 140.0, '2025-08-14', 'Borderline readings, diet changes recommended');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (10, 132, 125.0, '2025-09-03', 'Age-related monitoring');

-- High BP only (vitals_bp > 140)
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (6, 155, 130.0, '2025-05-08', 'Elevated blood pressure, medication adjusted');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (4, 162, 115.0, '2025-10-15', 'High BP follow-up, needs closer monitoring');

-- High glucose only (vitals_glucose > 200)
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (9, 130, 245.0, '2025-11-20', 'Elevated glucose, diabetes screening ordered');
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (2, 122, 218.5, '2025-12-05', 'High glucose detected, dietary consultation scheduled');

-- BOTH high BP AND high glucose (vitals_bp > 140 AND vitals_glucose > 200)
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (10, 158, 230.0, '2026-01-10', 'Critical vitals, immediate intervention required');

-- Additional normal record
INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (5, 119, 97.0, '2026-02-14', 'Follow-up, vitals improved');
