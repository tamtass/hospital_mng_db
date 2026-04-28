-- 20 Complex Queries — run after all setup files
USE HospitalDB;
GO

-- Q01: INNER JOIN — full appointment details
SELECT
    a.Appt_ID,
    p.First_Name + ' ' + p.Last_Name  AS Patient,
    d.First_Name + ' ' + d.Last_Name  AS Doctor,
    d.Specialization,
    dep.Dept_Name,
    a.Appt_Date,
    a.Status
FROM Appointments a
INNER JOIN Patients     p   ON a.Patient_ID = p.Patient_ID
INNER JOIN Doctors      d   ON a.Doctor_ID  = d.Doctor_ID
INNER JOIN Departments  dep ON d.Dept_ID    = dep.Dept_ID
ORDER BY a.Appt_Date DESC;
GO

-- Q02: LEFT JOIN — patients who have never had an appointment
SELECT
    p.Patient_ID,
    p.First_Name + ' ' + p.Last_Name AS Patient_Name,
    DATEDIFF(YEAR, p.DOB, GETDATE()) AS Age,
    p.Blood_Type,
    p.Insurance_Policy_No
FROM Patients p
LEFT JOIN Appointments a ON p.Patient_ID = a.Patient_ID
WHERE a.Appt_ID IS NULL;
GO

-- Q03: GROUP BY + HAVING — doctors with more than 1 appointment
SELECT
    d.Doctor_ID,
    d.First_Name + ' ' + d.Last_Name AS Doctor_Name,
    d.Specialization,
    COUNT(a.Appt_ID) AS Appointment_Count
FROM Doctors d
JOIN Appointments a ON d.Doctor_ID = a.Doctor_ID
GROUP BY d.Doctor_ID, d.First_Name, d.Last_Name, d.Specialization
HAVING COUNT(a.Appt_ID) > 1
ORDER BY Appointment_Count DESC;
GO

-- Q04: Subquery — doctors with above-average appointment load
SELECT
    d.First_Name + ' ' + d.Last_Name AS Doctor_Name,
    d.Specialization,
    COUNT(a.Appt_ID) AS Appointment_Count
FROM Doctors d
JOIN Appointments a ON d.Doctor_ID = a.Doctor_ID
GROUP BY d.Doctor_ID, d.First_Name, d.Last_Name, d.Specialization
HAVING COUNT(a.Appt_ID) > (
    SELECT AVG(cnt)
    FROM (SELECT COUNT(Appt_ID) AS cnt FROM Appointments GROUP BY Doctor_ID) sub
);
GO

-- Q05: FOR JSON PATH — patient appointment list as JSON
SELECT
    p.Patient_ID,
    p.First_Name + ' ' + p.Last_Name AS Patient_Name,
    (
        SELECT
            a.Appt_ID,
            a.Appt_Date,
            a.Status,
            d.First_Name + ' ' + d.Last_Name AS Doctor,
            d.Specialization
        FROM Appointments a
        JOIN Doctors d ON a.Doctor_ID = d.Doctor_ID
        WHERE a.Patient_ID = p.Patient_ID
        FOR JSON PATH
    ) AS Appointments_JSON
FROM Patients p
WHERE EXISTS (SELECT 1 FROM Appointments a WHERE a.Patient_ID = p.Patient_ID)
FOR JSON PATH;
GO

-- Q06: STRING_AGG — comma-separated medication list per patient
SELECT
    p.First_Name + ' ' + p.Last_Name                                    AS Patient_Name,
    STRING_AGG(m.Med_Name, ', ') WITHIN GROUP (ORDER BY m.Med_Name)     AS Medications,
    COUNT(DISTINCT m.Med_ID)                                             AS Medication_Count
FROM Patients p
JOIN Appointments  a  ON p.Patient_ID = a.Patient_ID
JOIN Prescriptions pr ON a.Appt_ID   = pr.Appt_ID
JOIN Medications   m  ON pr.Med_ID   = m.Med_ID
GROUP BY p.Patient_ID, p.First_Name, p.Last_Name;
GO

-- Q07: EXCEPT — patients who have never been invoiced
SELECT Patient_ID, First_Name + ' ' + Last_Name AS Patient_Name, Contact_Number
FROM Patients
EXCEPT
SELECT DISTINCT p.Patient_ID, p.First_Name + ' ' + p.Last_Name, p.Contact_Number
FROM Patients p
JOIN Invoices i ON p.Patient_ID = i.Patient_ID;
GO

-- Q08: INTERSECT — patient IDs that have both appointments AND medical records
SELECT Patient_ID FROM Appointments
INTERSECT
SELECT Patient_ID FROM Medical_History;
GO

-- Q09: Window RANK — rank doctors by appointment count within their department
SELECT
    dep.Dept_Name,
    d.First_Name + ' ' + d.Last_Name AS Doctor_Name,
    COUNT(a.Appt_ID)                 AS Appt_Count,
    RANK() OVER (
        PARTITION BY dep.Dept_ID
        ORDER BY COUNT(a.Appt_ID) DESC
    ) AS Rank_In_Dept
FROM Doctors d
LEFT JOIN Appointments  a   ON d.Doctor_ID = a.Doctor_ID
JOIN      Departments   dep ON d.Dept_ID   = dep.Dept_ID
GROUP BY dep.Dept_ID, dep.Dept_Name, d.Doctor_ID, d.First_Name, d.Last_Name;
GO

-- Q10: CTE — monthly appointment volume and completion rate
WITH MonthlyCTE AS (
    SELECT
        YEAR(Appt_Date)        AS Yr,
        MONTH(Appt_Date)       AS Mo,
        DATENAME(MONTH, Appt_Date) AS Month_Name,
        COUNT(*)               AS Total,
        SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS Completed,
        SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled
    FROM Appointments
    GROUP BY YEAR(Appt_Date), MONTH(Appt_Date), DATENAME(MONTH, Appt_Date)
)
SELECT
    Yr, Month_Name, Total, Completed, Cancelled,
    CAST(Completed * 100.0 / NULLIF(Total, 0) AS DECIMAL(5,2)) AS Completion_Pct
FROM MonthlyCTE
ORDER BY Yr, Mo;
GO

-- Q11: Recursive CTE — staff reporting chain
WITH StaffChain AS (
    SELECT Staff_ID, Staff_Name, Role, Supervisor_ID, 0 AS Depth
    FROM   Staff_Hierarchy
    WHERE  Supervisor_ID IS NULL

    UNION ALL

    SELECT sh.Staff_ID, sh.Staff_Name, sh.Role, sh.Supervisor_ID, sc.Depth + 1
    FROM   Staff_Hierarchy sh
    JOIN   StaffChain sc ON sh.Supervisor_ID = sc.Staff_ID
)
SELECT
    REPLICATE('  ', Depth) + Staff_Name AS Staff_Name,
    Role,
    Depth AS Level
FROM StaffChain
ORDER BY Depth, Staff_Name;
GO

-- Q12: EXISTS — patients with overdue unpaid invoices
SELECT
    p.Patient_ID,
    p.First_Name + ' ' + p.Last_Name AS Patient_Name,
    p.Contact_Number,
    SUM(i.Total_Amount)              AS Total_Overdue
FROM Patients p
JOIN Invoices i ON p.Patient_ID = i.Patient_ID
WHERE i.Paid_Status = 0
  AND i.Due_Date < CAST(GETDATE() AS DATE)
  AND EXISTS (
      SELECT 1 FROM Invoices
      WHERE Patient_ID = p.Patient_ID
        AND Paid_Status = 0
        AND Due_Date < CAST(GETDATE() AS DATE)
  )
GROUP BY p.Patient_ID, p.First_Name, p.Last_Name, p.Contact_Number;
GO

-- Q13: CASE — patient risk classification based on severity & age
SELECT
    p.First_Name + ' ' + p.Last_Name AS Patient_Name,
    DATEDIFF(YEAR, p.DOB, GETDATE()) AS Age,
    p.Blood_Type,
    latest.Severity,
    CASE
        WHEN latest.Severity = 'Critical'                        THEN 'HIGH RISK'
        WHEN latest.Severity = 'Severe'                          THEN 'MEDIUM-HIGH RISK'
        WHEN DATEDIFF(YEAR, p.DOB, GETDATE()) > 65              THEN 'MEDIUM RISK (Age)'
        WHEN latest.Severity = 'Moderate'                        THEN 'MEDIUM RISK'
        ELSE 'LOW RISK'
    END AS Risk_Level
FROM Patients p
OUTER APPLY (
    SELECT TOP 1 Severity
    FROM Medical_History
    WHERE Patient_ID = p.Patient_ID
    ORDER BY Treatment_Date DESC
) latest;
GO

-- Q14: OUTER APPLY — latest appointment per patient
SELECT
    p.Patient_ID,
    p.First_Name + ' ' + p.Last_Name AS Patient_Name,
    last_appt.Appt_Date              AS Last_Appointment,
    last_appt.Status,
    d.First_Name + ' ' + d.Last_Name AS Last_Doctor
FROM Patients p
OUTER APPLY (
    SELECT TOP 1 Appt_Date, Status, Doctor_ID
    FROM   Appointments
    WHERE  Patient_ID = p.Patient_ID
    ORDER  BY Appt_Date DESC
) last_appt
LEFT JOIN Doctors d ON last_appt.Doctor_ID = d.Doctor_ID;
GO

-- Q15: FOR JSON — department budget summary
SELECT
    dep.Dept_Name,
    dep.Budget,
    dep.Location,
    COUNT(DISTINCT d.Doctor_ID) AS Doctors,
    COUNT(DISTINCT r.Room_ID)   AS Rooms
FROM Departments dep
LEFT JOIN Doctors d ON dep.Dept_ID = d.Dept_ID
LEFT JOIN Rooms   r ON dep.Dept_ID = r.Dept_ID
GROUP BY dep.Dept_ID, dep.Dept_Name, dep.Budget, dep.Location
FOR JSON PATH;
GO

-- Q16: Multi-join aggregation — prescription cost per patient
SELECT
    p.First_Name + ' ' + p.Last_Name AS Patient_Name,
    COUNT(DISTINCT pr.Presc_ID)      AS Total_Prescriptions,
    SUM(m.Unit_Cost * pr.Quantity)   AS Medication_Cost,
    AVG(m.Unit_Cost)                 AS Avg_Med_Unit_Cost,
    MAX(m.Unit_Cost)                 AS Most_Expensive_Unit
FROM Patients p
JOIN Appointments  a  ON p.Patient_ID = a.Patient_ID
JOIN Prescriptions pr ON a.Appt_ID   = pr.Appt_ID
JOIN Medications   m  ON pr.Med_ID   = m.Med_ID
GROUP BY p.Patient_ID, p.First_Name, p.Last_Name
ORDER BY Medication_Cost DESC;
GO

-- Q17: Department budget vs. collected revenue
SELECT
    dep.Dept_Name,
    dep.Budget                                                              AS Allocated_Budget,
    ISNULL(SUM(i.Total_Amount), 0)                                          AS Total_Revenue,
    dep.Budget - ISNULL(SUM(i.Total_Amount), 0)                             AS Remaining,
    CAST(ISNULL(SUM(i.Total_Amount), 0) / dep.Budget * 100 AS DECIMAL(5,2)) AS Utilization_Pct
FROM Departments dep
LEFT JOIN Doctors      d   ON dep.Dept_ID   = d.Dept_ID
LEFT JOIN Appointments a   ON d.Doctor_ID   = a.Doctor_ID
LEFT JOIN Invoices     i   ON a.Appt_ID     = i.Appt_ID
GROUP BY dep.Dept_ID, dep.Dept_Name, dep.Budget
ORDER BY Utilization_Pct DESC;
GO

-- Q18: Medication stock status report
SELECT
    Med_ID, Med_Name, Manufacturer, Category,
    Stock_Level, Unit_Cost, Expiry_Date,
    CASE
        WHEN Stock_Level = 0       THEN 'OUT OF STOCK'
        WHEN Stock_Level < 50      THEN 'CRITICAL'
        WHEN Stock_Level < 150     THEN 'LOW'
        ELSE                            'ADEQUATE'
    END AS Stock_Status,
    CASE
        WHEN Expiry_Date < CAST(GETDATE() AS DATE)              THEN 'EXPIRED'
        WHEN Expiry_Date < DATEADD(MONTH, 3, GETDATE())         THEN 'EXPIRING SOON'
        ELSE                                                          'OK'
    END AS Expiry_Status
FROM Medications
ORDER BY Stock_Level ASC;
GO

-- Q19: STRING_AGG medications per doctor (via subquery for distinct)
SELECT
    d.First_Name + ' ' + d.Last_Name AS Doctor_Name,
    d.Specialization,
    dep.Dept_Name,
    COUNT(DISTINCT a.Appt_ID) AS Appointments,
    (
        SELECT STRING_AGG(sub.Med_Name, ', ') WITHIN GROUP (ORDER BY sub.Med_Name)
        FROM (
            SELECT DISTINCT m2.Med_Name
            FROM Prescriptions pr2
            JOIN Medications   m2  ON pr2.Med_ID   = m2.Med_ID
            JOIN Appointments  a2  ON pr2.Appt_ID  = a2.Appt_ID
            WHERE a2.Doctor_ID = d.Doctor_ID
        ) sub
    ) AS Prescribed_Meds
FROM Doctors d
JOIN Departments  dep ON d.Dept_ID   = dep.Dept_ID
LEFT JOIN Appointments a ON d.Doctor_ID = a.Doctor_ID
GROUP BY d.Doctor_ID, d.First_Name, d.Last_Name, d.Specialization, dep.Dept_Name;
GO

-- Q20: Running total of appointments by day (window SUM)
SELECT
    CAST(Appt_Date AS DATE)  AS Appointment_Day,
    COUNT(*)                 AS Daily_Count,
    SUM(COUNT(*)) OVER (
        ORDER BY CAST(Appt_Date AS DATE)
    )                        AS Running_Total
FROM Appointments
WHERE Status <> 'Cancelled'
GROUP BY CAST(Appt_Date AS DATE)
ORDER BY Appointment_Day;
GO
