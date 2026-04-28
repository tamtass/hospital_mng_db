-- Stored Procedures — run after 03_views.sql
USE HospitalDB;
GO

-- ============================================================
-- SP 1: Schedule Appointment (parameterized, OUTPUT param)
-- ============================================================
CREATE PROCEDURE sp_ScheduleAppointment
    @PatientID INT,
    @DoctorID  INT,
    @ApptDate  DATETIME,
    @Notes     NVARCHAR(MAX) = NULL,
    @ApptID    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Doctors  WHERE Doctor_ID  = @DoctorID)
        THROW 50001, 'Doctor not found.',  1;

    IF NOT EXISTS (SELECT 1 FROM Patients WHERE Patient_ID = @PatientID)
        THROW 50002, 'Patient not found.', 1;

    IF EXISTS (
        SELECT 1 FROM Appointments
        WHERE Doctor_ID = @DoctorID
          AND Appt_Date = @ApptDate
          AND Status NOT IN ('Cancelled','No-Show')
    )
        THROW 50003, 'Doctor already has an appointment at this time.', 1;

    INSERT INTO Appointments (Patient_ID, Doctor_ID, Appt_Date, Status, Notes)
    VALUES (@PatientID, @DoctorID, @ApptDate, 'Scheduled', @Notes);

    SET @ApptID = SCOPE_IDENTITY();
END;
GO

-- ============================================================
-- SP 2: Department Statistics (OUTPUT parameters)
-- ============================================================
CREATE PROCEDURE sp_GetDepartmentStats
    @DeptID           INT,
    @DoctorCount      INT          OUTPUT,
    @TotalBudget      DECIMAL(12,2) OUTPUT,
    @AppointmentCount INT          OUTPUT,
    @AvgInvoiceAmount DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT @DoctorCount = COUNT(*)
    FROM   Doctors WHERE Dept_ID = @DeptID;

    SELECT @TotalBudget = Budget
    FROM   Departments WHERE Dept_ID = @DeptID;

    SELECT @AppointmentCount = COUNT(a.Appt_ID)
    FROM   Appointments a
    JOIN   Doctors d ON a.Doctor_ID = d.Doctor_ID
    WHERE  d.Dept_ID = @DeptID;

    SELECT @AvgInvoiceAmount = AVG(i.Total_Amount)
    FROM   Invoices i
    JOIN   Appointments a ON i.Appt_ID = a.Appt_ID
    JOIN   Doctors      d ON a.Doctor_ID = d.Doctor_ID
    WHERE  d.Dept_ID = @DeptID;
END;
GO

-- ============================================================
-- SP 3: Recursive staff hierarchy via CTE
-- ============================================================
CREATE PROCEDURE sp_GetStaffHierarchy
    @RootStaffID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    WITH StaffCTE AS (
        SELECT
            Staff_ID, Staff_Name, Role, Supervisor_ID, Salary, Dept_ID,
            0 AS Lvl,
            CAST(Staff_Name AS NVARCHAR(MAX)) AS Path
        FROM Staff_Hierarchy
        WHERE (@RootStaffID IS NULL     AND Supervisor_ID IS NULL)
           OR (@RootStaffID IS NOT NULL AND Staff_ID = @RootStaffID)

        UNION ALL

        SELECT
            sh.Staff_ID, sh.Staff_Name, sh.Role, sh.Supervisor_ID, sh.Salary, sh.Dept_ID,
            cte.Lvl + 1,
            CAST(cte.Path + N' > ' + sh.Staff_Name AS NVARCHAR(MAX))
        FROM Staff_Hierarchy sh
        INNER JOIN StaffCTE cte ON sh.Supervisor_ID = cte.Staff_ID
    )
    SELECT
        cte.Staff_ID,
        REPLICATE(N'  ', cte.Lvl) + cte.Staff_Name AS Staff_Name,
        cte.Role,
        cte.Lvl AS Hierarchy_Level,
        cte.Path,
        cte.Salary,
        d.Dept_Name
    FROM StaffCTE cte
    LEFT JOIN Departments d ON cte.Dept_ID = d.Dept_ID
    ORDER BY cte.Path;
END;
GO

-- ============================================================
-- SP 4a: Update medication stock (called by SP 4b — nested exec)
-- ============================================================
CREATE PROCEDURE sp_UpdateMedicationStock
    @MedID        INT,
    @QuantityUsed INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Medications
    SET    Stock_Level = Stock_Level - @QuantityUsed
    WHERE  Med_ID = @MedID AND Stock_Level >= @QuantityUsed;

    IF @@ROWCOUNT = 0
        THROW 50010, 'Insufficient stock for the requested medication.', 1;
END;
GO

-- ============================================================
-- SP 4b: Generate Invoice — nested EXEC of sp_UpdateMedicationStock
-- ============================================================
CREATE PROCEDURE sp_GenerateInvoice
    @ApptID        INT,
    @PaymentMethod NVARCHAR(50) = NULL,
    @InvoiceID     INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;

    BEGIN TRY
        DECLARE @PatientID    INT;
        DECLARE @TotalAmount  DECIMAL(10,2);

        SELECT @PatientID = Patient_ID
        FROM   Appointments WHERE Appt_ID = @ApptID;

        IF @PatientID IS NULL
            THROW 50020, 'Appointment not found.', 1;

        -- Base consultation fee + medication costs
        SELECT @TotalAmount = ISNULL(SUM(m.Unit_Cost * pr.Quantity), 0) + 200.00
        FROM   Prescriptions pr
        JOIN   Medications m ON pr.Med_ID = m.Med_ID
        WHERE  pr.Appt_ID = @ApptID;

        INSERT INTO Invoices (Patient_ID, Appt_ID, Total_Amount, Issue_Date, Due_Date, Payment_Method)
        VALUES (
            @PatientID, @ApptID, @TotalAmount,
            CAST(GETDATE() AS DATE),
            DATEADD(DAY, 14, CAST(GETDATE() AS DATE)),
            @PaymentMethod
        );

        SET @InvoiceID = SCOPE_IDENTITY();

        -- Nested exec: deduct stock for every prescription in this appointment
        DECLARE @MedID   INT;
        DECLARE @Qty     INT;
        DECLARE med_cur CURSOR LOCAL FAST_FORWARD FOR
            SELECT Med_ID, Quantity FROM Prescriptions WHERE Appt_ID = @ApptID;

        OPEN med_cur;
        FETCH NEXT FROM med_cur INTO @MedID, @Qty;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC sp_UpdateMedicationStock @MedID, @Qty;   -- nested call
            FETCH NEXT FROM med_cur INTO @MedID, @Qty;
        END;
        CLOSE med_cur;
        DEALLOCATE med_cur;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO

-- ============================================================
-- SP 5: Search Patients (parameterized, nullable filters)
-- ============================================================
CREATE PROCEDURE sp_SearchPatients
    @SearchTerm  NVARCHAR(100) = NULL,
    @BloodType   NVARCHAR(5)   = NULL,
    @HasInsurance BIT          = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.Patient_ID,
        p.First_Name + ' ' + p.Last_Name       AS Full_Name,
        DATEDIFF(YEAR, p.DOB, GETDATE())        AS Age,
        p.Gender,
        p.Blood_Type,
        p.Contact_Number,
        p.Insurance_Policy_No,
        COUNT(a.Appt_ID)                        AS Total_Appointments
    FROM Patients p
    LEFT JOIN Appointments a ON p.Patient_ID = a.Patient_ID
    WHERE
        (@SearchTerm   IS NULL OR (p.First_Name + ' ' + p.Last_Name) LIKE '%' + @SearchTerm + '%')
        AND (@BloodType IS NULL OR p.Blood_Type = @BloodType)
        AND (
            @HasInsurance IS NULL
            OR (@HasInsurance = 1 AND p.Insurance_Policy_No IS NOT NULL)
            OR (@HasInsurance = 0 AND p.Insurance_Policy_No IS NULL)
        )
    GROUP BY p.Patient_ID, p.First_Name, p.Last_Name, p.DOB,
             p.Gender, p.Blood_Type, p.Contact_Number, p.Insurance_Policy_No
    ORDER BY p.Last_Name, p.First_Name;
END;
GO

-- ============================================================
-- SP 6: Full Patient Record (multi-result-set)
-- ============================================================
CREATE PROCEDURE sp_GetPatientRecord
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Basic demographics
    SELECT Patient_ID, First_Name, Last_Name, DOB,
           DATEDIFF(YEAR, DOB, GETDATE()) AS Age,
           Gender, Blood_Type, Contact_Number, Address, Insurance_Policy_No
    FROM   Patients WHERE Patient_ID = @PatientID;

    -- Appointment history
    SELECT
        a.Appt_ID, a.Appt_Date, a.Status,
        d.First_Name + ' ' + d.Last_Name AS Doctor,
        d.Specialization, dep.Dept_Name, a.Notes
    FROM Appointments a
    JOIN Doctors     d   ON a.Doctor_ID = d.Doctor_ID
    JOIN Departments dep ON d.Dept_ID   = dep.Dept_ID
    WHERE a.Patient_ID = @PatientID
    ORDER BY a.Appt_Date DESC;

    -- Medical history
    SELECT
        mh.Diagnosis, mh.Treatment_Date, mh.Severity, mh.Notes,
        d.First_Name + ' ' + d.Last_Name AS Doctor
    FROM Medical_History mh
    JOIN Doctors d ON mh.Doctor_ID = d.Doctor_ID
    WHERE mh.Patient_ID = @PatientID
    ORDER BY mh.Treatment_Date DESC;

    -- Financial summary (from view)
    SELECT * FROM vw_PatientFinancials WHERE Patient_ID = @PatientID;
END;
GO
