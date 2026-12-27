-- 00_init.sql
-- Creates the healthcare_risk database, the four tables, and loads the CSVs in /data.
--
-- Run from the REPO ROOT:
--
-- WARNING: drops and recreates a database named healthcare_risk.

\set ON_ERROR_STOP on

DROP DATABASE IF EXISTS healthcare_risk;
CREATE DATABASE healthcare_risk;
\c healthcare_risk

CREATE TABLE diagnosis (
    DiagnosisID   INT PRIMARY KEY,
    DiagnosisName VARCHAR(255) NOT NULL
);
\copy diagnosis FROM 'data/diagnosis.csv' WITH (FORMAT csv, HEADER true)

CREATE TABLE outcomes (
    OutcomeID   INT PRIMARY KEY,
    OutcomeName VARCHAR(255) NOT NULL
);
\copy outcomes FROM 'data/outcomes.csv' WITH (FORMAT csv, HEADER true)

CREATE TABLE patients (
    PatientID     INT PRIMARY KEY,
    Name          VARCHAR(255),
    Age           INT,
    Gender        CHAR(1),
    DiagnosisID   INT REFERENCES diagnosis(DiagnosisID),
    AdmissionDate DATE,
    DischargeDate DATE,
    OutcomeID     INT REFERENCES outcomes(OutcomeID),
    TreatmentCost DECIMAL(10, 2)
);
\copy patients FROM 'data/patients.csv' WITH (FORMAT csv, HEADER true)

CREATE TABLE labs (
    LabID       INT PRIMARY KEY,
    PatientID   INT REFERENCES patients(PatientID),
    TestName    VARCHAR(255),
    Result      DECIMAL(10, 2),
    NormalRange VARCHAR(255)
);
\copy labs FROM 'data/labs.csv' WITH (FORMAT csv, HEADER true)

-- Foreign keys do not create indexes in PostgreSQL; labs is joined on PatientID constantly.
CREATE INDEX idx_labs_patientid ON labs (PatientID);

ANALYZE;
