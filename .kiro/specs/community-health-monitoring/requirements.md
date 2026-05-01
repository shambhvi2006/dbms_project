# Requirements Document

## Introduction

The Smart Community Health Monitoring & Appointment Management System is a full-stack web application designed for community health centers. The system enables patient registration, doctor management, appointment booking with conflict detection, health record tracking with automated vital sign alerts, and reporting dashboards. The application uses a Node.js/Express backend, MySQL database with advanced SQL features (views, triggers, stored procedures, cursors), and a single-page frontend built with plain HTML, CSS, and vanilla JavaScript.

## Glossary

- **System**: The Smart Community Health Monitoring & Appointment Management System as a whole
- **Backend**: The Node.js + Express.js REST API server (backend/server.js) that connects to MySQL and serves JSON responses
- **Frontend**: The single-page HTML application (frontend/index.html) with embedded CSS and JavaScript that communicates with the Backend via fetch requests
- **Database**: The MySQL relational database storing all application data, views, triggers, stored procedures, and cursors
- **Patient**: A person registered in the system with a name, age, phone number, and address, stored in the PATIENT table
- **Doctor**: A medical professional registered in the system with a name, specialty, phone number, and availability status, stored in the DOCTOR table
- **Appointment**: A scheduled meeting between a Patient and a Doctor at a specific date and time, stored in the APPOINTMENT table with status tracking
- **Health_Record**: A set of vital sign measurements (blood pressure, glucose level) recorded for a Patient on a specific date, stored in the HEALTH_RECORD table
- **Alert**: An automated notification generated when a Patient's vital signs exceed safe thresholds, stored in the ALERTS table
- **PatientVitals_View**: A MySQL VIEW that aggregates average blood pressure, average glucose, and total record count per Patient
- **Trigger_High_Vitals**: An AFTER INSERT trigger on the HEALTH_RECORD table that creates an Alert when blood pressure exceeds 140 or glucose exceeds 200
- **Proc_Book_Appointment**: A stored procedure that books an Appointment within a transaction, checking for scheduling conflicts and signaling an error if a conflict exists
- **Proc_Cancel_Appointment**: A stored procedure that updates an Appointment status to 'cancelled'
- **Proc_Generate_Health_Summary**: A stored procedure that uses a CURSOR to iterate through all Patients and insert summary records into the HEALTH_SUMMARY table
- **HEALTH_SUMMARY**: A log table that stores generated health summary records produced by Proc_Generate_Health_Summary
- **Dashboard**: The main landing page of the Frontend showing stat cards, recent appointments, and recent alerts
- **Sidebar**: The persistent navigation panel on the left side of the Frontend containing links to all seven pages
- **Toast_Notification**: A temporary pop-up message displayed in the Frontend to confirm actions or report errors
- **Stat_Card**: A visual card component on the Dashboard displaying a key metric (e.g., total patients, total appointments)

## Requirements

### Requirement 1: Database Schema Definition

**User Story:** As a database administrator, I want a complete MySQL schema with proper table definitions and constraints, so that the application has a reliable and normalized data foundation.

#### Acceptance Criteria

1. THE Database SHALL define a PATIENT table with columns patient_id (INT, AUTO_INCREMENT, PRIMARY KEY), name (VARCHAR), age (INT), phone (VARCHAR), address (TEXT), and created_at (TIMESTAMP DEFAULT CURRENT_TIMESTAMP)
2. THE Database SHALL define a DOCTOR table with columns doctor_id (INT, AUTO_INCREMENT, PRIMARY KEY), name (VARCHAR), specialty (VARCHAR), phone (VARCHAR), and available (BOOLEAN DEFAULT TRUE)
3. THE Database SHALL define an APPOINTMENT table with columns appt_id (INT, AUTO_INCREMENT, PRIMARY KEY), patient_id (INT), doctor_id (INT), appt_date (DATE), appt_time (TIME), and status (ENUM('scheduled','completed','cancelled') DEFAULT 'scheduled')
4. THE Database SHALL define a HEALTH_RECORD table with columns record_id (INT, AUTO_INCREMENT, PRIMARY KEY), patient_id (INT), vitals_bp (INT), vitals_glucose (INT), record_date (DATE), and notes (TEXT)
5. THE Database SHALL define an ALERTS table with columns alert_id (INT, AUTO_INCREMENT, PRIMARY KEY), patient_id (INT), message (VARCHAR), and created_at (TIMESTAMP DEFAULT CURRENT_TIMESTAMP)
6. THE Database SHALL define a HEALTH_SUMMARY table with columns summary_id (INT, AUTO_INCREMENT, PRIMARY KEY), patient_id (INT), patient_name (VARCHAR), avg_bp (DECIMAL), avg_glucose (DECIMAL), total_records (INT), and generated_at (TIMESTAMP DEFAULT CURRENT_TIMESTAMP)
7. THE Database SHALL enforce foreign key constraints on APPOINTMENT.patient_id referencing PATIENT.patient_id, APPOINTMENT.doctor_id referencing DOCTOR.doctor_id, HEALTH_RECORD.patient_id referencing PATIENT.patient_id, and ALERTS.patient_id referencing PATIENT.patient_id using ALTER TABLE statements
8. THE Database SHALL include DROP TABLE IF EXISTS statements before every CREATE TABLE statement to allow repeatable schema execution
9. THE Database SHALL include at least one ALTER TABLE statement that adds a constraint separately from the CREATE TABLE definition

### Requirement 2: Database View for Patient Vitals Aggregation

**User Story:** As a health center administrator, I want aggregated vital sign statistics per patient, so that I can quickly review patient health trends without writing complex queries.

#### Acceptance Criteria

1. THE Database SHALL define a PatientVitals VIEW that returns patient_id, patient name, average blood pressure (AVG of vitals_bp), average glucose level (AVG of vitals_glucose), and total record count (COUNT of records) per Patient
2. THE PatientVitals_View SHALL use GROUP BY to aggregate records from the HEALTH_RECORD table joined with the PATIENT table
3. THE PatientVitals_View SHALL return zero rows for Patients with no Health_Records when queried with an outer join, or omit Patients with no records when using an inner join

### Requirement 3: Trigger for High Vitals Alert Generation

**User Story:** As a nurse, I want the system to automatically flag patients with dangerously high vital signs, so that medical staff can respond promptly.

#### Acceptance Criteria

1. WHEN a new Health_Record is inserted with vitals_bp greater than 140, THE Trigger_High_Vitals SHALL insert an Alert with a message indicating high blood pressure for the corresponding Patient
2. WHEN a new Health_Record is inserted with vitals_glucose greater than 200, THE Trigger_High_Vitals SHALL insert an Alert with a message indicating high glucose for the corresponding Patient
3. WHEN a new Health_Record is inserted with vitals_bp greater than 140 AND vitals_glucose greater than 200, THE Trigger_High_Vitals SHALL insert separate Alerts for each condition
4. WHEN a new Health_Record is inserted with vitals_bp at or below 140 AND vitals_glucose at or below 200, THE Trigger_High_Vitals SHALL not insert any Alert

### Requirement 4: Stored Procedure for Appointment Booking

**User Story:** As a receptionist, I want to book appointments with automatic conflict detection, so that no two appointments overlap for the same doctor at the same time.

#### Acceptance Criteria

1. WHEN Proc_Book_Appointment is called with a patient_id, doctor_id, appointment date, and appointment time, THE Database SHALL check for existing scheduled Appointments for the same Doctor on the same date and time
2. IF a scheduling conflict is detected, THEN THE Proc_Book_Appointment SHALL signal an error using SQLSTATE '45000' with a descriptive message and roll back the transaction
3. WHEN no scheduling conflict exists, THE Proc_Book_Appointment SHALL insert a new Appointment record and commit the transaction
4. THE Proc_Book_Appointment SHALL use explicit START TRANSACTION and COMMIT/ROLLBACK statements to demonstrate ACID properties

### Requirement 5: Stored Procedure for Appointment Cancellation

**User Story:** As a receptionist, I want to cancel appointments by updating their status, so that the appointment history is preserved rather than deleted.

#### Acceptance Criteria

1. WHEN Proc_Cancel_Appointment is called with an appt_id, THE Database SHALL update the Appointment status to 'cancelled'
2. IF the specified appt_id does not exist, THEN THE Proc_Cancel_Appointment SHALL signal an error or return an indication that no Appointment was found

### Requirement 6: Stored Procedure for Health Summary Generation with Cursor

**User Story:** As a health center administrator, I want to generate a health summary report for all patients, so that I can review aggregated health data in a log table.

#### Acceptance Criteria

1. WHEN Proc_Generate_Health_Summary is called, THE Database SHALL declare a CURSOR that iterates through all Patients
2. THE Proc_Generate_Health_Summary SHALL use a CONTINUE HANDLER for NOT FOUND condition to detect when the cursor has no more rows
3. THE Proc_Generate_Health_Summary SHALL compute average blood pressure, average glucose, and total record count for each Patient during cursor iteration
4. THE Proc_Generate_Health_Summary SHALL insert a summary record into the HEALTH_SUMMARY table for each Patient processed by the cursor
5. THE Proc_Generate_Health_Summary SHALL properly open and close the cursor

### Requirement 7: Seed Data Population

**User Story:** As a developer, I want pre-populated test data, so that I can demonstrate and test all system features immediately after setup.

#### Acceptance Criteria

1. THE Database SHALL be seeded with 10 Patient records containing varied names, ages, phone numbers, and addresses
2. THE Database SHALL be seeded with 5 Doctor records containing varied names, specialties, phone numbers, and availability statuses
3. THE Database SHALL be seeded with 20 Appointment records referencing valid Patient and Doctor IDs with varied dates, times, and statuses
4. THE Database SHALL be seeded with 15 Health_Record entries referencing valid Patient IDs, including at least 2 records with vitals_bp greater than 140 and at least 2 records with vitals_glucose greater than 200 to trigger Alerts
5. THE seed data SHALL use INSERT statements with explicit column names

### Requirement 8: Backend REST API for Patient Management

**User Story:** As a frontend developer, I want REST endpoints for patient CRUD operations, so that the Frontend can register and retrieve patient information.

#### Acceptance Criteria

1. WHEN a POST request is sent to /api/patients with a JSON body containing name, age, phone, and address, THE Backend SHALL insert a new Patient record and return the created Patient as JSON with HTTP status 201
2. WHEN a GET request is sent to /api/patients, THE Backend SHALL return a JSON array of all Patient records with HTTP status 200
3. WHEN a GET request is sent to /api/patients/:id, THE Backend SHALL return the Patient record joined with the Patient's Health_Records as JSON with HTTP status 200
4. IF a GET request is sent to /api/patients/:id for a non-existent Patient, THEN THE Backend SHALL return an error message with HTTP status 404
5. IF a POST request to /api/patients is missing required fields, THEN THE Backend SHALL return a validation error with HTTP status 400

### Requirement 9: Backend REST API for Doctor Management

**User Story:** As a frontend developer, I want REST endpoints for doctor management, so that the Frontend can add and list doctors.

#### Acceptance Criteria

1. WHEN a POST request is sent to /api/doctors with a JSON body containing name, specialty, phone, and available, THE Backend SHALL insert a new Doctor record and return the created Doctor as JSON with HTTP status 201
2. WHEN a GET request is sent to /api/doctors, THE Backend SHALL return a JSON array of all Doctor records with HTTP status 200
3. IF a POST request to /api/doctors is missing required fields, THEN THE Backend SHALL return a validation error with HTTP status 400

### Requirement 10: Backend REST API for Appointment Management

**User Story:** As a frontend developer, I want REST endpoints for appointment booking, listing, and cancellation, so that the Frontend can manage the full appointment lifecycle.

#### Acceptance Criteria

1. WHEN a POST request is sent to /api/appointments with patient_id, doctor_id, appt_date, and appt_time, THE Backend SHALL call Proc_Book_Appointment and return the result as JSON with HTTP status 201
2. IF Proc_Book_Appointment signals a conflict error, THEN THE Backend SHALL return the conflict message with HTTP status 409
3. WHEN a GET request is sent to /api/appointments, THE Backend SHALL return a JSON array of all Appointments joined with Patient names and Doctor names (3-table JOIN of APPOINTMENT, PATIENT, and DOCTOR) with HTTP status 200
4. WHEN a PUT request is sent to /api/appointments/:id/cancel, THE Backend SHALL call Proc_Cancel_Appointment and return a success message with HTTP status 200
5. IF a cancellation request references a non-existent Appointment, THEN THE Backend SHALL return an error message with HTTP status 404

### Requirement 11: Backend REST API for Health Record Management

**User Story:** As a frontend developer, I want REST endpoints for recording and retrieving patient vitals, so that the Frontend can manage health records and trigger automated alerts.

#### Acceptance Criteria

1. WHEN a POST request is sent to /api/health-records with patient_id, vitals_bp, vitals_glucose, record_date, and notes, THE Backend SHALL insert a new Health_Record and return the created record as JSON with HTTP status 201
2. WHEN a GET request is sent to /api/health-records/:patient_id, THE Backend SHALL return a JSON array of all Health_Records for the specified Patient ordered by record_date descending with HTTP status 200
3. IF a POST request to /api/health-records references a non-existent Patient, THEN THE Backend SHALL return an error message with HTTP status 400

### Requirement 12: Backend REST API for Alerts

**User Story:** As a frontend developer, I want a REST endpoint to retrieve alerts, so that the Frontend can display automated health notifications.

#### Acceptance Criteria

1. WHEN a GET request is sent to /api/alerts, THE Backend SHALL return a JSON array of all Alerts joined with the corresponding Patient name, ordered by created_at descending, with HTTP status 200

### Requirement 13: Backend REST API for Reports

**User Story:** As a frontend developer, I want REST endpoints for health reports, so that the Frontend can display aggregated patient vitals and high-risk patient lists.

#### Acceptance Criteria

1. WHEN a GET request is sent to /api/reports/vitals, THE Backend SHALL return the results of the PatientVitals_View as a JSON array with HTTP status 200
2. WHEN a GET request is sent to /api/reports/high-glucose, THE Backend SHALL return a JSON array of Patients whose average glucose level exceeds 150, using AVG, GROUP BY, and HAVING clauses, with HTTP status 200
3. THE Backend SHALL include patient_id, patient name, and average glucose level in the high-glucose report response

### Requirement 14: Backend Server Configuration

**User Story:** As a developer, I want the backend server properly configured with CORS and error handling, so that the Frontend can communicate with the Backend reliably.

#### Acceptance Criteria

1. THE Backend SHALL use the cors middleware to allow cross-origin requests from the Frontend
2. THE Backend SHALL parse incoming JSON request bodies using express.json() middleware
3. THE Backend SHALL connect to MySQL using the mysql2 package with a connection pool
4. IF an unhandled error occurs in any endpoint, THEN THE Backend SHALL return a JSON error response with HTTP status 500
5. THE Backend SHALL listen on a configurable port (default 3000) and log a startup message to the console

### Requirement 15: Frontend Single-Page Application Structure

**User Story:** As a user, I want a single-page dashboard application with sidebar navigation, so that I can access all system features without page reloads.

#### Acceptance Criteria

1. THE Frontend SHALL be a single index.html file containing all CSS and JavaScript inline with no external dependencies except Google Fonts
2. THE Frontend SHALL display a persistent Sidebar on the left side with navigation links to seven pages: Dashboard, Patients, Doctors, Appointments, Health Records, Alerts, and Reports
3. THE Sidebar SHALL include icons for each navigation item
4. WHEN a Sidebar navigation link is clicked, THE Frontend SHALL show the corresponding page section and hide all other page sections without triggering a page reload
5. THE Frontend SHALL display the Dashboard page by default on initial load

### Requirement 16: Frontend Dashboard Page

**User Story:** As a health center administrator, I want a dashboard overview, so that I can see key metrics and recent activity at a glance.

#### Acceptance Criteria

1. THE Frontend Dashboard SHALL display Stat_Cards showing total number of Patients, total number of Doctors, total number of Appointments, and total number of Alerts
2. THE Frontend Dashboard SHALL display a table of the most recent Appointments including patient name, doctor name, date, time, and status
3. THE Frontend Dashboard SHALL display a table of the most recent Alerts including patient name, message, and timestamp
4. WHEN the Dashboard page is shown, THE Frontend SHALL fetch current data from the Backend API endpoints

### Requirement 17: Frontend Patient Management Page

**User Story:** As a receptionist, I want to view all patients and register new ones through the web interface, so that I can manage patient records efficiently.

#### Acceptance Criteria

1. THE Frontend Patients page SHALL display a table of all Patients with columns for name, age, phone, address, and registration date
2. THE Frontend Patients page SHALL display an inline registration form with fields for name, age, phone, and address
3. WHEN the registration form is submitted, THE Frontend SHALL send a POST request to /api/patients and display a Toast_Notification confirming success or reporting an error
4. WHEN a new Patient is successfully registered, THE Frontend SHALL refresh the Patients table to include the new record

### Requirement 18: Frontend Doctor Management Page

**User Story:** As an administrator, I want to view all doctors and add new ones through the web interface, so that I can manage the medical staff directory.

#### Acceptance Criteria

1. THE Frontend Doctors page SHALL display a table of all Doctors with columns for name, specialty, phone, and availability status
2. THE Frontend Doctors page SHALL display an inline form to add a new Doctor with fields for name, specialty, phone, and availability
3. WHEN the add doctor form is submitted, THE Frontend SHALL send a POST request to /api/doctors and display a Toast_Notification confirming success or reporting an error
4. WHEN a new Doctor is successfully added, THE Frontend SHALL refresh the Doctors table to include the new record

### Requirement 19: Frontend Appointment Management Page

**User Story:** As a receptionist, I want to view, book, and cancel appointments through the web interface, so that I can manage the appointment schedule.

#### Acceptance Criteria

1. THE Frontend Appointments page SHALL display a table of all Appointments with columns for patient name, doctor name, date, time, and status (from the 3-table JOIN endpoint)
2. THE Frontend Appointments page SHALL display a booking form with dropdown selectors for Patient and Doctor, and input fields for date and time
3. WHEN the booking form is submitted, THE Frontend SHALL send a POST request to /api/appointments and display a Toast_Notification confirming success
4. IF the Backend returns a conflict error (HTTP 409), THEN THE Frontend SHALL display a Toast_Notification with the scheduling conflict message
5. THE Frontend Appointments page SHALL display a cancel button for each scheduled Appointment
6. WHEN a cancel button is clicked, THE Frontend SHALL send a PUT request to /api/appointments/:id/cancel and refresh the Appointments table
7. THE Frontend SHALL display status badges with distinct visual styling for 'scheduled', 'completed', and 'cancelled' statuses

### Requirement 20: Frontend Health Records Page

**User Story:** As a nurse, I want to view patient vitals history and record new measurements, so that I can track patient health over time and trigger automated alerts.

#### Acceptance Criteria

1. THE Frontend Health Records page SHALL display a dropdown selector to choose a Patient
2. WHEN a Patient is selected, THE Frontend SHALL fetch and display a table of the Patient's Health_Records with columns for date, blood pressure, glucose level, and notes
3. THE Frontend Health Records page SHALL display a form to add a new Health_Record with fields for patient selector, blood pressure, glucose, date, and notes
4. WHEN the add record form is submitted, THE Frontend SHALL send a POST request to /api/health-records and display a Toast_Notification confirming success
5. WHEN a new Health_Record is added with vitals that exceed alert thresholds, THE Frontend SHALL display a Toast_Notification warning that an alert has been generated

### Requirement 21: Frontend Alerts Page

**User Story:** As a medical staff member, I want to view all health alerts with visual severity indicators, so that I can prioritize patient follow-ups.

#### Acceptance Criteria

1. THE Frontend Alerts page SHALL display a table of all Alerts with columns for patient name, alert message, and timestamp
2. THE Frontend Alerts page SHALL color-code Alert rows: red background for Alerts containing "High BP" or high blood pressure messages, and amber background for Alerts containing "High Glucose" messages
3. WHEN the Alerts page is shown, THE Frontend SHALL fetch current Alert data from the Backend API

### Requirement 22: Frontend Reports Page

**User Story:** As a health center administrator, I want to view aggregated vitals reports and high-risk patient lists, so that I can make informed decisions about patient care.

#### Acceptance Criteria

1. THE Frontend Reports page SHALL display a table showing the PatientVitals_View data with columns for patient name, average blood pressure, average glucose, and total records
2. THE Frontend Reports page SHALL display a separate table showing Patients with average glucose exceeding 150, with columns for patient name and average glucose level
3. WHEN the Reports page is shown, THE Frontend SHALL fetch data from /api/reports/vitals and /api/reports/high-glucose endpoints

### Requirement 23: Frontend Visual Design

**User Story:** As a user, I want a clean, professional medical-themed interface, so that the application is visually appealing and easy to use.

#### Acceptance Criteria

1. THE Frontend SHALL use a white background with teal/green accent color (#1D9E75) for primary interactive elements, headers, and the Sidebar
2. THE Frontend SHALL use Google Fonts for typography
3. THE Frontend SHALL display responsive tables that adapt to different screen widths
4. THE Frontend SHALL display loading states while data is being fetched from the Backend
5. THE Frontend SHALL display Toast_Notifications for action confirmations and error messages that automatically dismiss after a timeout
6. THE Frontend SHALL display status badges with distinct colors for Appointment statuses (e.g., green for scheduled, blue for completed, gray for cancelled)

### Requirement 24: Project File Structure and Configuration

**User Story:** As a developer, I want a well-organized project structure with clear documentation, so that I can set up and run the application easily.

#### Acceptance Criteria

1. THE System SHALL organize files into four directories: backend/ (containing server.js and package.json), frontend/ (containing index.html), sql/ (containing schema.sql and seed.sql), and the project root (containing README.md)
2. THE backend/package.json SHALL declare express, mysql2, and cors as dependencies
3. THE README.md SHALL include setup instructions covering database creation, schema execution, seed data loading, backend dependency installation, and application startup
4. THE README.md SHALL document all available API endpoints with their HTTP methods and paths

### Requirement 25: SQL Feature Completeness for Grading

**User Story:** As a student, I want the SQL implementation to demonstrate all required database concepts, so that the project meets all grading criteria.

#### Acceptance Criteria

1. THE Database SHALL demonstrate DDL statements including CREATE TABLE, ALTER TABLE (for adding constraints), and DROP TABLE IF EXISTS
2. THE Database SHALL demonstrate DML statements including INSERT, UPDATE (in Proc_Cancel_Appointment), and DELETE capability via API
3. THE Database SHALL demonstrate a SELECT query with a 3-table JOIN across PATIENT, APPOINTMENT, and DOCTOR tables
4. THE Database SHALL demonstrate subqueries and aggregate functions (AVG, COUNT) in the PatientVitals_View and high-glucose report
5. THE Database SHALL demonstrate GROUP BY with HAVING clause in the high-glucose report query
6. THE Database SHALL demonstrate a VIEW (PatientVitals)
7. THE Database SHALL demonstrate STORED PROCEDURES with input parameters and TRANSACTION/ROLLBACK logic (Proc_Book_Appointment)
8. THE Database SHALL demonstrate a TRIGGER (Trigger_High_Vitals) with conditional logic
9. THE Database SHALL demonstrate a CURSOR in Proc_Generate_Health_Summary that loops through Patients and inserts into HEALTH_SUMMARY
10. THE Database SHALL demonstrate exception handling using SIGNAL SQLSTATE and a HANDLER for NOT FOUND condition
11. THE Proc_Book_Appointment SHALL demonstrate ACID properties through explicit transaction management with START TRANSACTION, COMMIT, and ROLLBACK
