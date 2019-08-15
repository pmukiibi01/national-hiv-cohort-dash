-- HIV Cohort Database Schema
CREATE DATABASE IF NOT EXISTS hiv_cohort;
USE hiv_cohort;

-- Patients table
CREATE TABLE patients (
    patient_id VARCHAR(50) PRIMARY KEY,
    facility_id VARCHAR(50),
    age_at_enrollment INT,
    gender ENUM('M', 'F', 'Other'),
    enrollment_date DATE,
    enrollment_reason ENUM('New', 'Transfer', 'Re-enrollment'),
    baseline_cd4 INT,
    baseline_viral_load DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Encounters table
CREATE TABLE encounters (
    encounter_id VARCHAR(50) PRIMARY KEY,
    patient_id VARCHAR(50),
    facility_id VARCHAR(50),
    encounter_date DATE,
    encounter_type ENUM('Clinical', 'Pharmacy', 'Laboratory', 'Adherence'),
    provider_id VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- Lab results table
CREATE TABLE lab_results (
    lab_id VARCHAR(50) PRIMARY KEY,
    patient_id VARCHAR(50),
    facility_id VARCHAR(50),
    test_date DATE,
    test_type ENUM('CD4', 'Viral Load', 'Hematology', 'Chemistry'),
    test_value DECIMAL(10,2),
    test_unit VARCHAR(20),
    is_undetectable BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- Pharmacy refills table
CREATE TABLE pharmacy_refills (
    refill_id VARCHAR(50) PRIMARY KEY,
    patient_id VARCHAR(50),
    facility_id VARCHAR(50),
    refill_date DATE,
    medication VARCHAR(100),
    quantity_dispensed INT,
    days_supply INT,
    next_appointment_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- Facilities table
CREATE TABLE facilities (
    facility_id VARCHAR(50) PRIMARY KEY,
    facility_name VARCHAR(200),
    district VARCHAR(100),
    region VARCHAR(100),
    facility_type ENUM('Hospital', 'Health Center', 'Clinic', 'Pharmacy'),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample data
INSERT INTO facilities (facility_id, facility_name, district, region, facility_type, latitude, longitude) VALUES
('FAC001', 'Kampala Central Hospital', 'Kampala', 'Central', 'Hospital', 0.3476, 32.5825),
('FAC002', 'Mulago National Referral Hospital', 'Kampala', 'Central', 'Hospital', 0.3476, 32.5825),
('FAC003', 'Jinja Regional Hospital', 'Jinja', 'Eastern', 'Hospital', 0.4244, 33.2042),
('FAC004', 'Mbarara Regional Hospital', 'Mbarara', 'Western', 'Hospital', -0.6100, 30.6500),
('FAC005', 'Gulu Regional Hospital', 'Gulu', 'Northern', 'Hospital', 2.7800, 32.3000);

-- Insert sample patients
INSERT INTO patients (patient_id, facility_id, age_at_enrollment, gender, enrollment_date, enrollment_reason, baseline_cd4, baseline_viral_load) VALUES
('PAT001', 'FAC001', 28, 'F', '2023-01-15', 'New', 350, 15000.00),
('PAT002', 'FAC001', 35, 'M', '2023-01-20', 'Transfer', 280, 25000.00),
('PAT003', 'FAC002', 42, 'F', '2023-02-01', 'New', 180, 50000.00),
('PAT004', 'FAC003', 31, 'M', '2023-02-10', 'New', 420, 8000.00),
('PAT005', 'FAC004', 29, 'F', '2023-02-15', 'Re-enrollment', 320, 12000.00);

-- Insert sample encounters
INSERT INTO encounters (encounter_id, patient_id, facility_id, encounter_date, encounter_type, provider_id) VALUES
('ENC001', 'PAT001', 'FAC001', '2023-01-15', 'Clinical', 'PROV001'),
('ENC002', 'PAT001', 'FAC001', '2023-02-15', 'Clinical', 'PROV001'),
('ENC003', 'PAT001', 'FAC001', '2023-03-15', 'Clinical', 'PROV001'),
('ENC004', 'PAT002', 'FAC001', '2023-01-20', 'Clinical', 'PROV002'),
('ENC005', 'PAT003', 'FAC002', '2023-02-01', 'Clinical', 'PROV003');

-- Insert sample lab results
INSERT INTO lab_results (lab_id, patient_id, facility_id, test_date, test_type, test_value, test_unit, is_undetectable) VALUES
('LAB001', 'PAT001', 'FAC001', '2023-01-15', 'CD4', 350.00, 'cells/mm3', FALSE),
('LAB002', 'PAT001', 'FAC001', '2023-01-15', 'Viral Load', 15000.00, 'copies/mL', FALSE),
('LAB003', 'PAT001', 'FAC001', '2023-03-15', 'CD4', 420.00, 'cells/mm3', FALSE),
('LAB004', 'PAT001', 'FAC001', '2023-03-15', 'Viral Load', 200.00, 'copies/mL', TRUE),
('LAB005', 'PAT002', 'FAC001', '2023-01-20', 'CD4', 280.00, 'cells/mm3', FALSE);

-- Insert sample pharmacy refills
INSERT INTO pharmacy_refills (refill_id, patient_id, facility_id, refill_date, medication, quantity_dispensed, days_supply, next_appointment_date) VALUES
('REF001', 'PAT001', 'FAC001', '2023-01-15', 'TDF/3TC/EFV', 30, 30, '2023-02-15'),
('REF002', 'PAT001', 'FAC001', '2023-02-15', 'TDF/3TC/EFV', 30, 30, '2023-03-15'),
('REF003', 'PAT001', 'FAC001', '2023-03-15', 'TDF/3TC/EFV', 30, 30, '2023-04-15'),
('REF004', 'PAT002', 'FAC001', '2023-01-20', 'TDF/3TC/DTG', 30, 30, '2023-02-20'),
('REF005', 'PAT003', 'FAC002', '2023-02-01', 'TDF/3TC/EFV', 30, 30, '2023-03-01');