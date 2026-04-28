-- Triggers — run after 02_seed_data.sql (so seed inserts are not affected)
USE HospitalDB;
GO

-- ============================================================
-- Trigger 1: Audit log for Appointments (INSERT / UPDATE / DELETE)
-- ============================================================
CREATE TRIGGER trg_AuditAppointments
ON Appointments
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERT
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (Table_Name, Action, Record_ID, New_Value)
        SELECT
            'Appointments', 'INSERT', i.Appt_ID,
            CONCAT('Patient:', i.Patient_ID, ' Doctor:', i.Doctor_ID,
                   ' Date:', CONVERT(NVARCHAR, i.Appt_Date, 120),
                   ' Status:', i.Status)
        FROM inserted i;
    END

    -- UPDATE
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (Table_Name, Action, Record_ID, Old_Value, New_Value)
        SELECT
            'Appointments', 'UPDATE', i.Appt_ID,
            CONCAT('Status:', d.Status, ' Date:', CONVERT(NVARCHAR, d.Appt_Date, 120)),
            CONCAT('Status:', i.Status, ' Date:', CONVERT(NVARCHAR, i.Appt_Date, 120))
        FROM inserted i
        JOIN deleted d ON i.Appt_ID = d.Appt_ID;
    END

    -- DELETE
    IF NOT EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (Table_Name, Action, Record_ID, Old_Value)
        SELECT
            'Appointments', 'DELETE', d.Appt_ID,
            CONCAT('Patient:', d.Patient_ID, ' Doctor:', d.Doctor_ID,
                   ' Date:', CONVERT(NVARCHAR, d.Appt_Date, 120))
        FROM deleted d;
    END
END;
GO

-- ============================================================
-- Trigger 2: Auto-update Room.Status when Appointment changes
-- ============================================================
CREATE TRIGGER trg_UpdateRoomStatus
ON Appointments
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Mark room Occupied when appointment is Scheduled
    UPDATE Rooms
    SET    Status = 'Occupied'
    FROM   Rooms r
    JOIN   inserted i ON r.Room_ID = i.Room_ID
    WHERE  i.Status = 'Scheduled' AND i.Room_ID IS NOT NULL;

    -- Mark room Available when appointment is done/cancelled/no-show
    UPDATE Rooms
    SET    Status = 'Available'
    FROM   Rooms r
    JOIN   inserted i ON r.Room_ID = i.Room_ID
    WHERE  i.Status IN ('Completed','Cancelled','No-Show') AND i.Room_ID IS NOT NULL;

    -- Free the old room if it changed on an UPDATE
    UPDATE Rooms
    SET    Status = 'Available'
    FROM   Rooms r
    JOIN   deleted d ON r.Room_ID = d.Room_ID
    WHERE  d.Room_ID IS NOT NULL
      AND  NOT EXISTS (SELECT 1 FROM inserted i WHERE i.Room_ID = d.Room_ID AND i.Status = 'Scheduled');
END;
GO

-- ============================================================
-- Trigger 3: Deduct medication stock after prescription INSERT
--            and prevent prescription if stock is insufficient
-- ============================================================
CREATE TRIGGER trg_ManageMedStock
ON Prescriptions
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Block if any prescribed item has insufficient stock
    IF EXISTS (
        SELECT 1
        FROM   inserted i
        JOIN   Medications m ON i.Med_ID = m.Med_ID
        WHERE  m.Stock_Level < i.Quantity
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50030, 'Prescription rejected: insufficient medication stock.', 1;
        RETURN;
    END

    -- Deduct stock
    UPDATE m
    SET    m.Stock_Level = m.Stock_Level - i.Quantity
    FROM   Medications m
    JOIN   inserted i ON m.Med_ID = i.Med_ID;
END;
GO
