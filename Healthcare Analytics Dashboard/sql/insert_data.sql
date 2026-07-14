-- Healthcare Analytics Dashboard - Sample Data Insertion (DML)
-- Seeds the Star Schema with representative records.

-- ==========================================
-- 1. Insert Payers
-- ==========================================
INSERT INTO dim_payers (payer_id, payer_name) VALUES 
(1, 'Medicare'),
(2, 'Medicaid'),
(3, 'Blue Cross'),
(4, 'Aetna'),
(5, 'UnitedHealthcare'),
(6, 'Self-Pay')
ON CONFLICT (payer_id) DO NOTHING;

-- ==========================================
-- 2. Insert Hospitals
-- ==========================================
INSERT INTO dim_hospitals (hospital_id, hospital_name) VALUES 
(1, 'Saint Luke Medical Center'),
(2, 'Green Valley Hospital'),
(3, 'Metro Health General'),
(4, 'St. Jude Research Hospital'),
(5, 'Apex Memorial Health')
ON CONFLICT (hospital_id) DO NOTHING;

-- ==========================================
-- 3. Insert Doctors
-- ==========================================
INSERT INTO dim_doctors (doctor_id, doctor_name, specialty) VALUES 
(1, 'Dr. Sarah Jenkins', 'Cardiology'),
(2, 'Dr. David Patel', 'Neurology'),
(3, 'Dr. Emily Wong', 'Pediatrics'),
(4, 'Dr. Marcus Vance', 'Emergency'),
(5, 'Dr. Helen Rostova', 'Oncology'),
(6, 'Dr. Alan Grant', 'Orthopedics'),
(7, 'Dr. Robert Chen', 'General Medicine'),
(8, 'Dr. Chloe Mercer', 'Cardiology'),
(9, 'Dr. James Carter', 'Neurology'),
(10, 'Dr. Linda Hamilton', 'Oncology')
ON CONFLICT (doctor_id) DO NOTHING;

-- ==========================================
-- 4. Insert Patients
-- ==========================================
INSERT INTO dim_patients (patient_id, age, gender, blood_group, bmi, diabetes, hypertension, city, state) VALUES 
('PAT00001', 62, 'Female', 'O+', 31.4, 1, 1, 'Chicago', 'IL'),
('PAT00002', 34, 'Male', 'A-', 24.2, 0, 0, 'New York', 'NY'),
('PAT00003', 78, 'Female', 'B+', 28.5, 0, 1, 'Houston', 'TX'),
('PAT00004', 15, 'Male', 'O-', 19.8, 0, 0, 'Phoenix', 'AZ'),
('PAT00005', 48, 'Female', 'AB+', 36.2, 1, 0, 'Los Angeles', 'CA'),
('PAT00006', 71, 'Male', 'A+', 30.1, 1, 1, 'Dallas', 'TX'),
('PAT00007', 55, 'Female', 'O+', 26.8, 0, 1, 'Seattle', 'WA'),
('PAT00008', 29, 'Male', 'B-', 22.4, 0, 0, 'Austin', 'TX'),
('PAT00009', 82, 'Female', 'O-', 25.1, 0, 1, 'Denver', 'CO'),
('PAT00010', 43, 'Male', 'AB-', 29.3, 1, 1, 'Miami', 'FL')
ON CONFLICT (patient_id) DO NOTHING;

-- ==========================================
-- 5. Insert Admissions Fact
-- ==========================================
INSERT INTO fact_admissions (
    patient_id, hospital_id, doctor_id, payer_id, department, diagnosis, treatment, 
    admission_date, discharge_date, length_of_stay, medical_cost, heart_rate, 
    blood_pressure, outcome, risk_score, risk_category
) VALUES 
('PAT00001', 1, 1, 1, 'Cardiology', 'Myocardial Infarction', 'Angioplasty & Stent Placement', '2024-04-18 10:14:02', '2024-04-26 10:14:02', 8, 21642.50, 82, '142/92', 'Recovered', 7, 'Critical Risk'),
('PAT00002', 2, 2, 3, 'Neurology', 'Migraine', 'Prophylactic Medication & IV Infusion', '2023-08-11 14:22:10', '2023-08-13 14:22:10', 2, 4800.00, 72, '118/76', 'Recovered', 0, 'Low Risk'),
('PAT00003', 3, 5, 2, 'Oncology', 'Neoplasm / Tumor', 'Chemotherapy Infusion', '2024-01-05 09:00:00', '2024-01-19 09:00:00', 14, 45200.00, 80, '138/88', 'Improved', 5, 'High Risk'),
('PAT00004', 4, 3, 5, 'Pediatrics', 'Bronchitis', 'Nebulizer Therapy', '2025-02-14 08:30:00', '2025-02-16 08:30:00', 2, 3200.00, 95, '110/72', 'Recovered', 0, 'Low Risk'),
('PAT00005', 5, 10, 4, 'Oncology', 'Breast Cancer', 'Radiation Therapy Planning', '2024-11-20 11:15:00', '2024-11-25 11:15:00', 5, 31250.00, 76, '126/82', 'Improved', 3, 'Moderate Risk'),
('PAT00006', 1, 7, 1, 'General Medicine', 'Pneumonia', 'Intravenous Antibiotics', '2023-12-10 16:40:00', '2023-12-18 16:40:00', 8, 14200.00, 88, '145/95', 'Recovered', 6, 'Critical Risk'),
('PAT00007', 3, 8, 3, 'Cardiology', 'Heart Failure', 'ACE Inhibitors & Pacemaker Adjustment', '2024-07-22 09:30:00', '2024-07-29 09:30:00', 7, 18900.00, 78, '135/85', 'Readmitted', 3, 'Moderate Risk'),
('PAT00008', 2, 4, 6, 'Emergency', 'Trauma / Fracture', 'Reduction & Splinting', '2025-03-05 13:00:00', '2025-03-07 13:00:00', 2, 6400.00, 68, '120/80', 'Recovered', 0, 'Low Risk'),
('PAT00009', 5, 9, 1, 'Neurology', 'Ischemic Stroke', 'Thrombolytic Therapy (tPA)', '2023-05-18 07:45:00', '2023-05-30 07:45:00', 12, 33500.00, 74, '155/98', 'Improved', 4, 'High Risk'),
('PAT00010', 4, 7, 5, 'General Medicine', 'Urinary Tract Infection', 'Oral Antibiotic Course', '2024-10-12 10:00:00', '2024-10-15 10:00:00', 3, 5200.00, 70, '132/84', 'Recovered', 5, 'High Risk');
