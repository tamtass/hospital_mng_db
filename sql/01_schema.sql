-- Hospital Management Database Schema
-- MSSQL (SQL Server 2017+)
-- Run this file first

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'HospitalDB')
    DROP DATABASE HospitalDB;
GO

CREATE DATABASE HospitalDB;
GO

USE HospitalDB;
GO

-- 1. DEPARTMENTS (no Head_Doctor_ID yet — circular ref resolved via ALTER below)
CREATE TABLE Departments (
    Dept_ID   INT PRIMARY KEY IDENTITY(1,1),
    Dept_Name NVARCHAR(100) NOT NULL UNIQUE,
    Location  NVARCHAR(100),
    Budget    DECIMAL(12,2) CHECK (Budget >= 0),
    Phone     NVARCHAR(15),
    Email     NVARCHAR(100)
);
GO

-- 2. STAFF_HIERARCHY (recursive self-ref)
CREATE TABLE Staff_Hierarchy (
    Staff_ID    INT PRIMARY KEY IDENTITY(1,1),
    Staff_Name  NVARCHAR(100) NOT NULL,
    Role        NVARCHAR(50)  NOT NULL,
    Supervisor_ID INT NULL,
    Hire_Date   DATE NOT NULL,
    Salary      DECIMAL(10,2) CHECK (Salary >= 0),
    Dept_ID     INT,
    FOREIGN KEY (Supervisor_ID) REFERENCES Staff_Hierarchy(Staff_ID),
    FOREIGN KEY (Dept_ID)       REFERENCES Departments(Dept_ID)
);
GO

-- 3. DOCTORS
CREATE TABLE Doctors (
    Doctor_ID      INT PRIMARY KEY IDENTITY(1,1),
    First_Name     NVARCHAR(50) NOT NULL,
    Last_Name      NVARCHAR(50) NOT NULL,
    Specialization NVARCHAR(100) NOT NULL,
    Dept_ID        INT,
    Phone          NVARCHAR(15),
    Email          NVARCHAR(100) UNIQUE,
    License_No     NVARCHAR(50)  UNIQUE NOT NULL,
    FOREIGN KEY (Dept_ID) REFERENCES Departments(Dept_ID)
);
GO

-- 4. PATIENTS
CREATE TABLE Patients (
    Patient_ID         INT PRIMARY KEY IDENTITY(1,1),
    First_Name         NVARCHAR(50) NOT NULL,
    Last_Name          NVARCHAR(50) NOT NULL,
    DOB                DATE NOT NULL,
    Gender             NCHAR(1) CHECK (Gender IN ('M','F','O')),
    Contact_Number     NVARCHAR(15),
    Address            NVARCHAR(200),
    Blood_Type         NVARCHAR(5),
    Insurance_Policy_No NVARCHAR(50)
);
GO

-- 5. ROOMS
CREATE TABLE Rooms (
    Room_ID     INT PRIMARY KEY IDENTITY(1,1),
    Room_Number NVARCHAR(10) NOT NULL UNIQUE,
    Room_Type   NVARCHAR(50) NOT NULL
        CHECK (Room_Type IN ('ICU','General','Private','Emergency','Operating')),
    Dept_ID     INT,
    Status      NVARCHAR(20) DEFAULT 'Available'
        CHECK (Status IN ('Available','Occupied','Maintenance')),
    Floor       INT NOT NULL,
    Capacity    INT DEFAULT 1 CHECK (Capacity > 0),
    FOREIGN KEY (Dept_ID) REFERENCES Departments(Dept_ID)
);
GO

-- 6. APPOINTMENTS
CREATE TABLE Appointments (
    Appt_ID    INT PRIMARY KEY IDENTITY(1,1),
    Patient_ID INT NOT NULL,
    Doctor_ID  INT NOT NULL,
    Appt_Date  DATETIME NOT NULL,
    Status     NVARCHAR(20) DEFAULT 'Scheduled'
        CHECK (Status IN ('Scheduled','Completed','Cancelled','No-Show')),
    Room_ID    INT NULL,
    Notes      NVARCHAR(MAX),
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID),
    FOREIGN KEY (Doctor_ID)  REFERENCES Doctors(Doctor_ID),
    FOREIGN KEY (Room_ID)    REFERENCES Rooms(Room_ID)
);
GO

-- 7. MEDICAL_HISTORY
CREATE TABLE Medical_History (
    Record_ID      INT PRIMARY KEY IDENTITY(1,1),
    Patient_ID     INT NOT NULL,
    Doctor_ID      INT NOT NULL,
    Diagnosis      NVARCHAR(255) NOT NULL,
    Treatment_Date DATE NOT NULL,
    Notes          NVARCHAR(MAX),
    Severity       NVARCHAR(20) DEFAULT 'Mild'
        CHECK (Severity IN ('Mild','Moderate','Severe','Critical')),
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID),
    FOREIGN KEY (Doctor_ID)  REFERENCES Doctors(Doctor_ID)
);
GO

-- 8. MEDICATIONS
CREATE TABLE Medications (
    Med_ID                INT PRIMARY KEY IDENTITY(1,1),
    Med_Name              NVARCHAR(100) NOT NULL,
    Manufacturer          NVARCHAR(100),
    Category              NVARCHAR(50),
    Unit_Cost             DECIMAL(10,2) CHECK (Unit_Cost >= 0),
    Stock_Level           INT DEFAULT 0 CHECK (Stock_Level >= 0),
    Expiry_Date           DATE,
    Requires_Prescription BIT DEFAULT 1
);
GO

-- 9. PRESCRIPTIONS
CREATE TABLE Prescriptions (
    Presc_ID     INT PRIMARY KEY IDENTITY(1,1),
    Appt_ID      INT NOT NULL,
    Med_ID       INT NOT NULL,
    Dosage       NVARCHAR(50) NOT NULL,
    Duration_Days INT CHECK (Duration_Days > 0),
    Frequency    NVARCHAR(50),
    Quantity     INT DEFAULT 1 CHECK (Quantity > 0),
    FOREIGN KEY (Appt_ID) REFERENCES Appointments(Appt_ID),
    FOREIGN KEY (Med_ID)  REFERENCES Medications(Med_ID)
);
GO

-- 10. INVOICES
CREATE TABLE Invoices (
    Invoice_ID     INT PRIMARY KEY IDENTITY(1,1),
    Patient_ID     INT NOT NULL,
    Appt_ID        INT NULL,
    Total_Amount   DECIMAL(10,2) NOT NULL CHECK (Total_Amount >= 0),
    Issue_Date     DATE DEFAULT CAST(GETDATE() AS DATE),
    Due_Date       DATE,
    Paid_Status    BIT DEFAULT 0,
    Payment_Method NVARCHAR(50)
        CHECK (Payment_Method IN ('Cash','Insurance','Card','Bank Transfer')),
    Notes          NVARCHAR(255),
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID),
    FOREIGN KEY (Appt_ID)    REFERENCES Appointments(Appt_ID)
);
GO

-- 11. AUDIT_LOG (populated by triggers)
CREATE TABLE Audit_Log (
    Log_ID     INT PRIMARY KEY IDENTITY(1,1),
    Table_Name NVARCHAR(50) NOT NULL,
    Action     NVARCHAR(10) NOT NULL CHECK (Action IN ('INSERT','UPDATE','DELETE')),
    Record_ID  INT,
    Changed_By NVARCHAR(100) DEFAULT SYSTEM_USER,
    Changed_At DATETIME     DEFAULT GETDATE(),
    Old_Value  NVARCHAR(MAX),
    New_Value  NVARCHAR(MAX)
);
GO

-- Resolve circular FK: Departments <-> Doctors
ALTER TABLE Departments ADD Head_Doctor_ID INT NULL;
GO
ALTER TABLE Departments ADD CONSTRAINT FK_Dept_HeadDoctor
    FOREIGN KEY (Head_Doctor_ID) REFERENCES Doctors(Doctor_ID);
GO
