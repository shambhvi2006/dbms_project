# Community Health Monitoring & Appointment Management System

A full-stack web application for community health centers. Manage patients, doctors, appointments, health records, alerts, and reports through a clean dashboard interface.

## Tech Stack

- **Backend**: Node.js + Express.js
- **Database**: MySQL
- **Frontend**: Plain HTML + CSS + Vanilla JavaScript (single file, no build step)

## Project Structure

```
project/
├── backend/
│   ├── server.js          # Express REST API server
│   ├── package.json       # Node.js dependencies
│   └── __tests__/         # Test infrastructure
│       └── setup.js       # Test database helpers
├── frontend/
│   └── index.html         # Single-page application
├── sql/
│   ├── schema.sql         # Database schema (tables, views, triggers, procedures)
│   └── seed.sql           # Sample data (10 patients, 5 doctors, 20 appointments, 15 health records)
└── README.md
```

## Setup Instructions

### 1. Create the Database

```sql
CREATE DATABASE community_health;
```

### 2. Import the Schema

```bash
mysql -u root -p community_health < sql/schema.sql
```

This creates all tables, foreign key constraints, the PatientVitals view, the trg_high_vitals trigger, and three stored procedures.

### 3. Import Seed Data

```bash
mysql -u root -p community_health < sql/seed.sql
```

### 4. Install Backend Dependencies

```bash
cd backend
npm install
```

### 5. Configure Database Connection (Optional)

The server connects to MySQL with these defaults. Set environment variables to override:

| Variable      | Default           |
|---------------|-------------------|
| `DB_HOST`     | `localhost`       |
| `DB_USER`     | `root`            |
| `DB_PASSWORD` | (empty)           |
| `DB_NAME`     | `community_health`|
| `PORT`        | `3000`            |

### 6. Start the Server

```bash
cd backend
node server.js
```

### 7. Open the Frontend

Open `frontend/index.html` in your browser. All API calls go to `http://localhost:3000`.

## API Endpoints

### Patients

| Method | Path                | Description                              |
|--------|---------------------|------------------------------------------|
| GET    | `/api/patients`     | List all patients                        |
| GET    | `/api/patients/:id` | Get patient with health records (JOIN)   |
| POST   | `/api/patients`     | Register a new patient                   |

### Doctors

| Method | Path            | Description          |
|--------|-----------------|----------------------|
| GET    | `/api/doctors`  | List all doctors     |
| POST   | `/api/doctors`  | Add a new doctor     |

### Appointments

| Method | Path                            | Description                                      |
|--------|---------------------------------|--------------------------------------------------|
| GET    | `/api/appointments`             | List all appointments (3-table JOIN)              |
| POST   | `/api/appointments`             | Book appointment (calls stored procedure)         |
| PUT    | `/api/appointments/:id/cancel`  | Cancel appointment (calls stored procedure)       |

### Health Records

| Method | Path                              | Description                        |
|--------|-----------------------------------|------------------------------------|
| GET    | `/api/health-records/:patient_id` | Get records for a patient          |
| POST   | `/api/health-records`             | Add a health record (trigger fires)|

### Alerts

| Method | Path          | Description                          |
|--------|---------------|--------------------------------------|
| GET    | `/api/alerts`  | List all alerts with patient names   |

### Reports

| Method | Path                           | Description                              |
|--------|--------------------------------|------------------------------------------|
| GET    | `/api/reports/vitals`          | Patient vitals summary (VIEW)            |
| GET    | `/api/reports/high-glucose`    | Patients with avg glucose > 150          |
| POST   | `/api/reports/generate-summary`| Generate health summary (cursor procedure)|

## Database Features

- **Tables**: PATIENT, DOCTOR, APPOINTMENT, HEALTH_RECORD, ALERTS, HEALTH_SUMMARY
- **VIEW**: PatientVitals — aggregated vitals per patient
- **TRIGGER**: trg_high_vitals — auto-generates alerts for BP > 140 or glucose > 200
- **Stored Procedures**:
  - `proc_book_appointment` — books with conflict detection and transactions
  - `proc_cancel_appointment` — cancels with existence check
  - `proc_generate_health_summary` — cursor-based batch summary generation
- **ALTER TABLE**: Foreign key constraints added via ALTER TABLE
- **ACID**: Demonstrated in the booking procedure with START TRANSACTION / COMMIT / ROLLBACK

## Running Tests

```bash
cd backend
npm test
```

Tests require a `community_health_test` database to be created and accessible with the same credentials.
