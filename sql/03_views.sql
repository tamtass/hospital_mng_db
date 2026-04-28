-- Views — run after 02_seed_data.sql
USE HospitalDB;
GO

-- View 1: Doctor workload summary
CREATE VIEW vw_DoctorWorkload AS
SELECT
    d.Doctor_ID,
    d.First_Name + ' ' + d.Last_Name AS Doctor_Name,
    d.Specialization,
    dep.Dept_Name,
    COUNT(a.Appt_ID)                                                  AS Total_Appointments,
    SUM(CASE WHEN a.Status = 'Completed'  THEN 1 ELSE 0 END)         AS Completed,
    SUM(CASE WHEN a.Status = 'Scheduled'  THEN 1 ELSE 0 END)         AS Scheduled,
    SUM(CASE WHEN a.Status = 'Cancelled'  THEN 1 ELSE 0 END)         AS Cancelled,
    SUM(CASE WHEN a.Status = 'No-Show'    THEN 1 ELSE 0 END)         AS No_Show
FROM Doctors d
LEFT JOIN Appointments  a   ON d.Doctor_ID  = a.Doctor_ID
LEFT JOIN Departments   dep ON d.Dept_ID    = dep.Dept_ID
GROUP BY d.Doctor_ID, d.First_Name, d.Last_Name, d.Specialization, dep.Dept_Name;
GO

-- View 2: Patient financial summary
CREATE VIEW vw_PatientFinancials AS
SELECT
    p.Patient_ID,
    p.First_Name + ' ' + p.Last_Name                                  AS Patient_Name,
    p.Insurance_Policy_No,
    COUNT(i.Invoice_ID)                                                AS Total_Invoices,
    ISNULL(SUM(i.Total_Amount), 0)                                     AS Total_Billed,
    ISNULL(SUM(CASE WHEN i.Paid_Status = 1 THEN i.Total_Amount END),0) AS Total_Paid,
    ISNULL(SUM(CASE WHEN i.Paid_Status = 0 THEN i.Total_Amount END),0) AS Outstanding_Balance
FROM Patients p
LEFT JOIN Invoices i ON p.Patient_ID = i.Patient_ID
GROUP BY p.Patient_ID, p.First_Name, p.Last_Name, p.Insurance_Policy_No;
GO

-- View 3: Department overview (doctors, rooms, appointments)
CREATE VIEW vw_DepartmentOverview AS
SELECT
    dep.Dept_ID,
    dep.Dept_Name,
    dep.Location,
    dep.Budget,
    hd.First_Name + ' ' + hd.Last_Name   AS Head_Doctor,
    COUNT(DISTINCT doc.Doctor_ID)         AS Doctor_Count,
    COUNT(DISTINCT r.Room_ID)             AS Room_Count,
    COUNT(DISTINCT a.Appt_ID)             AS Appointment_Count
FROM Departments dep
LEFT JOIN Doctors      hd  ON dep.Head_Doctor_ID = hd.Doctor_ID
LEFT JOIN Doctors      doc ON dep.Dept_ID = doc.Dept_ID
LEFT JOIN Rooms        r   ON dep.Dept_ID = r.Dept_ID
LEFT JOIN Appointments a   ON doc.Doctor_ID = a.Doctor_ID
GROUP BY dep.Dept_ID, dep.Dept_Name, dep.Location, dep.Budget,
         hd.First_Name, hd.Last_Name;
GO

-- View 4: Active prescriptions with patient & doctor context
CREATE VIEW vw_ActivePrescriptions AS
SELECT
    pr.Presc_ID,
    p.First_Name  + ' ' + p.Last_Name    AS Patient_Name,
    doc.First_Name + ' ' + doc.Last_Name AS Prescribing_Doctor,
    m.Med_Name,
    m.Category,
    pr.Dosage,
    pr.Frequency,
    pr.Duration_Days,
    pr.Quantity,
    a.Appt_Date AS Prescribed_On
FROM Prescriptions pr
JOIN Appointments a   ON pr.Appt_ID  = a.Appt_ID
JOIN Patients     p   ON a.Patient_ID = p.Patient_ID
JOIN Doctors      doc ON a.Doctor_ID  = doc.Doctor_ID
JOIN Medications  m   ON pr.Med_ID    = m.Med_ID;
GO
