-- Seed Data — run after 01_schema.sql, before 05_triggers.sql
USE HospitalDB;
GO

-- ===================== DEPARTMENTS =====================
SET IDENTITY_INSERT Departments ON;
INSERT INTO Departments (Dept_ID, Dept_Name, Location, Budget, Phone, Email) VALUES
(1,  'Cardiology',     'Building A, Floor 3',  500000.00, '555-0101', 'cardiology@hospital.com'),
(2,  'Neurology',      'Building B, Floor 2',  450000.00, '555-0102', 'neurology@hospital.com'),
(3,  'Orthopedics',    'Building A, Floor 1',  380000.00, '555-0103', 'ortho@hospital.com'),
(4,  'Pediatrics',     'Building C, Floor 1',  320000.00, '555-0104', 'pediatrics@hospital.com'),
(5,  'Emergency',      'Building D, Ground',   600000.00, '555-0105', 'er@hospital.com'),
(6,  'Oncology',       'Building B, Floor 3',  550000.00, '555-0106', 'oncology@hospital.com'),
(7,  'Radiology',      'Building A, Floor 2',  280000.00, '555-0107', 'radiology@hospital.com'),
(8,  'General Surgery','Building C, Floor 2',  420000.00, '555-0108', 'surgery@hospital.com'),
(9,  'Psychiatry',     'Building D, Floor 1',  300000.00, '555-0109', 'psych@hospital.com'),
(10, 'Dermatology',    'Building B, Floor 1',  250000.00, '555-0110', 'derma@hospital.com'),
(11, 'Gynecology',     'Building C, Floor 3',  340000.00, '555-0111', 'gynecology@hospital.com');
SET IDENTITY_INSERT Departments OFF;
GO

-- ===================== STAFF_HIERARCHY =====================
SET IDENTITY_INSERT Staff_Hierarchy ON;
INSERT INTO Staff_Hierarchy (Staff_ID, Staff_Name, Role, Supervisor_ID, Hire_Date, Salary, Dept_ID) VALUES
(1,  'James Richardson', 'Chief Medical Officer', NULL, '2010-03-15', 180000.00, 1),
(2,  'Sarah Mitchell',   'Head Nurse',            1,    '2012-06-20',  85000.00, 5),
(3,  'Robert Clarke',    'Senior Administrator',  1,    '2011-09-01',  90000.00, 1),
(4,  'Emily Watson',     'Nurse',                 2,    '2015-04-10',  65000.00, 5),
(5,  'Michael Torres',   'Nurse',                 2,    '2016-07-22',  63000.00, 4),
(6,  'Linda Park',       'Lab Technician',        3,    '2018-01-15',  58000.00, 7),
(7,  'David Kim',        'Pharmacist',            3,    '2017-05-30',  72000.00, 1),
(8,  'Jessica Adams',    'Receptionist',          3,    '2019-11-05',  42000.00, 1),
(9,  'Thomas Brown',     'Nurse',                 2,    '2020-02-28',  62000.00, 8),
(10, 'Amanda Green',     'Radiographer',          6,    '2021-08-14',  55000.00, 7),
(11, 'Steven White',     'Nurse',                 2,    '2022-03-07',  61000.00, 2),
(12, 'Patricia Lee',     'IT Support',            3,    '2019-06-18',  48000.00, 1);
SET IDENTITY_INSERT Staff_Hierarchy OFF;
GO

-- ===================== DOCTORS =====================
SET IDENTITY_INSERT Doctors ON;
INSERT INTO Doctors (Doctor_ID, First_Name, Last_Name, Specialization, Dept_ID, Phone, Email, License_No) VALUES
(1,  'Ava',       'Johnson',  'Cardiologist',       1,  '555-1001', 'a.johnson@hospital.com',  'LIC-2001'),
(2,  'Ethan',     'Martinez', 'Neurologist',        2,  '555-1002', 'e.martinez@hospital.com', 'LIC-2002'),
(3,  'Olivia',    'Brown',    'Orthopedic Surgeon', 3,  '555-1003', 'o.brown@hospital.com',    'LIC-2003'),
(4,  'Noah',      'Davis',    'Pediatrician',       4,  '555-1004', 'n.davis@hospital.com',    'LIC-2004'),
(5,  'Emma',      'Wilson',   'Emergency Physician',5,  '555-1005', 'e.wilson@hospital.com',   'LIC-2005'),
(6,  'Liam',      'Anderson', 'Oncologist',         6,  '555-1006', 'l.anderson@hospital.com', 'LIC-2006'),
(7,  'Sophia',    'Taylor',   'Radiologist',        7,  '555-1007', 's.taylor@hospital.com',   'LIC-2007'),
(8,  'Mason',     'Thomas',   'General Surgeon',    8,  '555-1008', 'm.thomas@hospital.com',   'LIC-2008'),
(9,  'Isabella',  'Jackson',  'Psychiatrist',       9,  '555-1009', 'i.jackson@hospital.com',  'LIC-2009'),
(10, 'James',     'White',    'Dermatologist',      10, '555-1010', 'j.white@hospital.com',    'LIC-2010'),
(11, 'Charlotte', 'Harris',   'Gynecologist',       11, '555-1011', 'c.harris@hospital.com',   'LIC-2011'),
(12, 'Benjamin',  'Clark',    'Cardiologist',       1,  '555-1012', 'b.clark@hospital.com',    'LIC-2012');
SET IDENTITY_INSERT Doctors OFF;
GO

-- Resolve circular ref — assign department heads
UPDATE Departments SET Head_Doctor_ID = 1  WHERE Dept_ID = 1;
UPDATE Departments SET Head_Doctor_ID = 2  WHERE Dept_ID = 2;
UPDATE Departments SET Head_Doctor_ID = 3  WHERE Dept_ID = 3;
UPDATE Departments SET Head_Doctor_ID = 4  WHERE Dept_ID = 4;
UPDATE Departments SET Head_Doctor_ID = 5  WHERE Dept_ID = 5;
UPDATE Departments SET Head_Doctor_ID = 6  WHERE Dept_ID = 6;
UPDATE Departments SET Head_Doctor_ID = 7  WHERE Dept_ID = 7;
UPDATE Departments SET Head_Doctor_ID = 8  WHERE Dept_ID = 8;
UPDATE Departments SET Head_Doctor_ID = 9  WHERE Dept_ID = 9;
UPDATE Departments SET Head_Doctor_ID = 10 WHERE Dept_ID = 10;
UPDATE Departments SET Head_Doctor_ID = 11 WHERE Dept_ID = 11;
GO

-- ===================== PATIENTS =====================
SET IDENTITY_INSERT Patients ON;
INSERT INTO Patients (Patient_ID, First_Name, Last_Name, DOB, Gender, Contact_Number, Address, Blood_Type, Insurance_Policy_No) VALUES
(1,  'Alice',   'Cooper',  '1985-03-12', 'F', '555-2001', '12 Maple St, Springfield',         'A+',  'INS-1001'),
(2,  'Bob',     'Turner',  '1972-07-25', 'M', '555-2002', '34 Oak Ave, Shelbyville',           'B+',  'INS-1002'),
(3,  'Carol',   'Evans',   '1990-11-08', 'F', '555-2003', '56 Pine Rd, Capital City',          'O-',  'INS-1003'),
(4,  'Daniel',  'Foster',  '1965-02-19', 'M', '555-2004', '78 Elm Dr, Ogdenville',             'AB+', 'INS-1004'),
(5,  'Eva',     'Garcia',  '1998-09-30', 'F', '555-2005', '90 Cedar Ln, North Haverbrook',     'A-',  NULL),
(6,  'Frank',   'Hall',    '1950-06-14', 'M', '555-2006', '101 Birch Blvd, Springfield',       'O+',  'INS-1006'),
(7,  'Grace',   'Hill',    '2005-12-01', 'F', '555-2007', '202 Walnut Way, Shelbyville',       'B-',  'INS-1007'),
(8,  'Henry',   'Ingram',  '1978-04-22', 'M', '555-2008', '303 Spruce St, Capital City',       'A+',  'INS-1008'),
(9,  'Iris',    'James',   '1995-08-15', 'F', '555-2009', '404 Fir Ave, Ogdenville',           'AB-', 'INS-1009'),
(10, 'Jack',    'King',    '1988-01-07', 'M', '555-2010', '505 Ash Rd, Springfield',           'O+',  NULL),
(11, 'Karen',   'Lewis',   '1962-10-30', 'F', '555-2011', '606 Magnolia Dr, North Haverbrook', 'A+',  'INS-1011'),
(12, 'Leo',     'Moore',   '2001-05-18', 'M', '555-2012', '707 Chestnut Ln, Shelbyville',      'B+',  'INS-1012'),
(13, 'Mia',     'Nelson',  '1975-03-25', 'F', '555-2013', '808 Maple Ave, Capital City',       'O-',  'INS-1013'),
(14, 'Nathan',  'Owen',    '1992-07-11', 'M', '555-2014', '909 Oak St, Springfield',           'AB+', 'INS-1014'),
(15, 'Olivia',  'Parker',  '1983-09-03', 'F', '555-2015', '1010 Pine Blvd, Ogdenville',        'A-',  'INS-1015');
SET IDENTITY_INSERT Patients OFF;
GO

-- ===================== ROOMS =====================
SET IDENTITY_INSERT Rooms ON;
INSERT INTO Rooms (Room_ID, Room_Number, Room_Type, Dept_ID, Status, Floor, Capacity) VALUES
(1,  'A101',  'General',   1,  'Available',   1, 2),
(2,  'A102',  'Private',   1,  'Occupied',    1, 1),
(3,  'A201',  'ICU',       1,  'Occupied',    2, 1),
(4,  'B101',  'General',   2,  'Available',   1, 2),
(5,  'B201',  'Private',   2,  'Maintenance', 2, 1),
(6,  'C101',  'General',   3,  'Available',   1, 2),
(7,  'D001',  'Emergency', 5,  'Occupied',    0, 4),
(8,  'D002',  'Emergency', 5,  'Available',   0, 4),
(9,  'C301',  'Operating', 8,  'Available',   3, 1),
(10, 'C302',  'Operating', 8,  'Occupied',    3, 1),
(11, 'B301',  'ICU',       6,  'Occupied',    3, 1),
(12, 'A301',  'General',   4,  'Available',   3, 3),
(13, 'B102',  'Private',   9,  'Available',   1, 1),
(14, 'C201',  'General',   11, 'Occupied',    2, 2),
(15, 'A102B', 'General',   10, 'Available',   1, 2);
SET IDENTITY_INSERT Rooms OFF;
GO

-- ===================== APPOINTMENTS =====================
SET IDENTITY_INSERT Appointments ON;
INSERT INTO Appointments (Appt_ID, Patient_ID, Doctor_ID, Appt_Date, Status, Room_ID, Notes) VALUES
(1,  1,  1,  '2025-01-10 09:00', 'Completed', 2,    'Routine cardiac checkup'),
(2,  2,  2,  '2025-01-12 10:30', 'Completed', 4,    'Migraine assessment'),
(3,  3,  3,  '2025-01-15 11:00', 'Completed', 6,    'Knee pain evaluation'),
(4,  4,  1,  '2025-01-20 14:00', 'Completed', 2,    'Post-op cardiac review'),
(5,  5,  5,  '2025-01-22 08:00', 'Completed', 7,    'Emergency - chest pain'),
(6,  6,  6,  '2025-02-01 09:30', 'Completed', 11,   'Chemotherapy session 1'),
(7,  7,  4,  '2025-02-05 10:00', 'Completed', 12,   'Annual pediatric checkup'),
(8,  8,  8,  '2025-02-10 13:00', 'Completed', 10,   'Appendectomy follow-up'),
(9,  9,  9,  '2025-02-14 15:00', 'Completed', 13,   'Therapy session'),
(10, 10, 10, '2025-02-20 11:00', 'Completed', 15,   'Skin rash assessment'),
(11, 11, 11, '2025-03-01 09:00', 'Completed', 14,   'Gynecology checkup'),
(12, 12, 4,  '2025-03-05 10:30', 'Completed', 12,   'Fever evaluation'),
(13, 13, 1,  '2025-03-10 14:00', 'Cancelled', NULL, 'Patient cancelled'),
(14, 14, 2,  '2025-03-15 09:00', 'Completed', 4,    'EEG follow-up'),
(15, 15, 3,  '2025-03-20 11:30', 'Scheduled', 6,    'Hip replacement consultation'),
(16, 1,  6,  '2025-04-01 09:00', 'Scheduled', 11,   'Cardiac oncology consult'),
(17, 2,  12, '2025-04-05 10:00', 'Scheduled', 2,    'Second cardiac opinion'),
(18, 6,  6,  '2025-04-10 09:30', 'Scheduled', 11,   'Chemotherapy session 2'),
(19, 3,  8,  '2025-04-15 13:00', 'No-Show',   NULL, 'Patient did not arrive'),
(20, 5,  1,  '2025-04-20 14:00', 'Scheduled', 2,    'Cardiac screening');
SET IDENTITY_INSERT Appointments OFF;
GO

-- ===================== MEDICAL_HISTORY =====================
SET IDENTITY_INSERT Medical_History ON;
INSERT INTO Medical_History (Record_ID, Patient_ID, Doctor_ID, Diagnosis, Treatment_Date, Notes, Severity) VALUES
(1,  1,  1,  'Atrial Fibrillation',         '2025-01-10', 'Prescribed blood thinners, scheduled follow-up', 'Moderate'),
(2,  2,  2,  'Chronic Migraine',             '2025-01-12', 'MRI normal, prescribed sumatriptan',            'Mild'),
(3,  3,  3,  'Meniscus Tear',                '2025-01-15', 'Physiotherapy 6 weeks recommended',             'Moderate'),
(4,  4,  1,  'Coronary Artery Disease',      '2025-01-20', 'Stent placed, on aspirin',                      'Severe'),
(5,  5,  5,  'Myocardial Infarction',        '2025-01-22', 'Emergency treatment, stabilized',               'Critical'),
(6,  6,  6,  'Lung Cancer Stage II',         '2025-02-01', 'Chemotherapy initiated',                        'Severe'),
(7,  7,  4,  'Healthy',                      '2025-02-05', 'All vaccinations up to date',                   'Mild'),
(8,  8,  8,  'Appendicitis',                 '2025-02-10', 'Appendectomy completed successfully',           'Moderate'),
(9,  9,  9,  'Generalized Anxiety Disorder', '2025-02-14', 'CBT therapy recommended',                       'Mild'),
(10, 10, 10, 'Psoriasis',                    '2025-02-20', 'Topical corticosteroids prescribed',            'Mild'),
(11, 11, 11, 'Uterine Fibroids',             '2025-03-01', 'Monitoring, surgery deferred',                  'Moderate'),
(12, 12, 4,  'Upper Respiratory Infection',  '2025-03-05', 'Antibiotics prescribed',                        'Mild'),
(13, 14, 2,  'Epilepsy',                     '2025-03-15', 'Medication dosage adjusted',                    'Moderate'),
(14, 15, 3,  'Osteoarthritis',               '2025-03-20', 'Hip replacement recommended',                   'Severe'),
(15, 1,  6,  'Potential Cardiac Tumor',      '2025-04-01', 'Further imaging required',                      'Moderate'),
(16, 2,  12, 'Hypertension',                 '2025-01-05', 'Lifestyle changes recommended',                 'Mild'),
(17, 5,  1,  'Atrial Septal Defect',         '2025-04-20', 'Watchful waiting',                              'Moderate');
SET IDENTITY_INSERT Medical_History OFF;
GO

-- ===================== MEDICATIONS =====================
SET IDENTITY_INSERT Medications ON;
INSERT INTO Medications (Med_ID, Med_Name, Manufacturer, Category, Unit_Cost, Stock_Level, Expiry_Date, Requires_Prescription) VALUES
(1,  'Warfarin 5mg',       'Pharma Inc',    'Anticoagulant',         0.50,   800,  '2026-06-30', 1),
(2,  'Sumatriptan 50mg',   'MigraCure',     'Antimigraine',          3.20,   200,  '2026-03-31', 1),
(3,  'Ibuprofen 400mg',    'GenPharm',      'NSAID',                 0.15,  1000,  '2027-01-31', 0),
(4,  'Aspirin 100mg',      'CardioLab',     'Antiplatelet',          0.10,  1200,  '2027-06-30', 0),
(5,  'Cisplatin 50mg',     'OncoChem',      'Chemotherapy',        150.00,    50,  '2025-12-31', 1),
(6,  'Amoxicillin 500mg',  'GenPharm',      'Antibiotic',            0.30,   600,  '2026-09-30', 1),
(7,  'Clobetasol 0.05%',   'DermaCo',       'Corticosteroid',        8.50,   150,  '2026-05-31', 1),
(8,  'Sertraline 50mg',    'MindMed',       'Antidepressant',        1.20,   300,  '2026-11-30', 1),
(9,  'Levetiracetam 500mg','NeuroPharm',    'Anticonvulsant',        2.80,   500,  '2026-08-31', 1),
(10, 'Metoprolol 50mg',    'CardioLab',     'Beta-blocker',          0.45,   600,  '2027-02-28', 1),
(11, 'Paracetamol 500mg',  'GenPharm',      'Analgesic',             0.08,  1200,  '2027-04-30', 0),
(12, 'Morphine 10mg',      'PainCare',      'Opioid Analgesic',      5.00,   100,  '2025-10-31', 1),
(13, 'Omeprazole 20mg',    'GastroLab',     'Proton Pump Inhibitor', 0.60,   500,  '2026-07-31', 0),
(14, 'Atorvastatin 20mg',  'CardioLab',     'Statin',                0.80,   350,  '2027-03-31', 1),
(15, 'Metformin 500mg',    'DiabetaCare',   'Antidiabetic',          0.25,   450,  '2026-12-31', 1);
SET IDENTITY_INSERT Medications OFF;
GO

-- ===================== PRESCRIPTIONS =====================
-- No IDENTITY_INSERT needed — Presc_IDs not referenced elsewhere
INSERT INTO Prescriptions (Appt_ID, Med_ID, Dosage, Duration_Days, Frequency, Quantity) VALUES
(1,  1,  '5mg',    90,  'Once daily',      90),
(1,  4,  '100mg', 180,  'Once daily',     180),
(2,  2,  '50mg',   30,  'As needed',       10),
(3,  3,  '400mg',  14,  'Three times daily',42),
(4,  14, '20mg',   90,  'Once daily',      90),
(5,  10, '50mg',   60,  'Twice daily',    120),
(6,  5,  '50mg IV', 7,  'Once per session', 1),
(7,  11, '500mg',   5,  'Three times daily',15),
(8,  12, '10mg',    3,  'Every 6 hours',   12),
(9,  8,  '50mg',   60,  'Once daily',      60),
(10, 7,  '0.05%',  30,  'Twice daily',      2),
(12, 6,  '500mg',   7,  'Three times daily',21),
(14, 9,  '500mg', 180,  'Twice daily',    360),
(14, 13, '20mg',   30,  'Once daily',      30),
(1,  10, '50mg',   90,  'Once daily',      90),
(4,  1,  '5mg',   180,  'Once daily',     180),
(5,  4,  '100mg', 365,  'Once daily',     365),
(8,  13, '20mg',   14,  'Once daily',      14),
(2,  11, '500mg',   7,  'As needed',        7),
(11, 3,  '400mg',   7,  'Twice daily',     14);
GO

-- ===================== INVOICES =====================
SET IDENTITY_INSERT Invoices ON;
INSERT INTO Invoices (Invoice_ID, Patient_ID, Appt_ID, Total_Amount, Issue_Date, Due_Date, Paid_Status, Payment_Method, Notes) VALUES
(1,  1,  1,  350.00,  '2025-01-10', '2025-01-24', 1, 'Insurance',     'Covered by plan'),
(2,  2,  2,  280.00,  '2025-01-12', '2025-01-26', 1, 'Card',          NULL),
(3,  3,  3,  420.00,  '2025-01-15', '2025-01-29', 1, 'Cash',          NULL),
(4,  4,  4,  1500.00, '2025-01-20', '2025-02-03', 1, 'Insurance',     'High complexity'),
(5,  5,  5,  8500.00, '2025-01-22', '2025-02-05', 0, 'Insurance',     'Emergency - claim pending'),
(6,  6,  6,  3200.00, '2025-02-01', '2025-02-15', 1, 'Bank Transfer', 'Chemotherapy billing'),
(7,  7,  7,  150.00,  '2025-02-05', '2025-02-19', 1, 'Cash',          NULL),
(8,  8,  8,  2800.00, '2025-02-10', '2025-02-24', 1, 'Insurance',     'Surgical procedure'),
(9,  9,  9,  200.00,  '2025-02-14', '2025-02-28', 0, NULL,            'Awaiting payment'),
(10, 10, 10, 180.00,  '2025-02-20', '2025-03-06', 1, 'Card',          NULL),
(11, 11, 11, 250.00,  '2025-03-01', '2025-03-15', 1, 'Insurance',     NULL),
(12, 12, 12, 120.00,  '2025-03-05', '2025-03-19', 1, 'Cash',          NULL),
(13, 14, 14, 320.00,  '2025-03-15', '2025-03-29', 0, NULL,            'Awaiting insurance approval'),
(14, 15, 15, 600.00,  '2025-03-20', '2025-04-03', 0, NULL,            'Pre-surgery consultation'),
(15, 6,  18, 3200.00, '2025-04-10', '2025-04-24', 0, NULL,            'Session 2 billing');
SET IDENTITY_INSERT Invoices OFF;
GO
