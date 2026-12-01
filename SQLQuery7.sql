
--Ass 6

USE Hospital;
GO

SELECT WardId, COUNT(*) AS PatientCount
FROM Patients
GROUP BY WardId;


SELECT AVG(Salary) AS AverageSalary
FROM Consultants;


SELECT
    MIN(Salary) AS MinimumSalary,
    MAX(Salary) AS MaximumSalary,
    AVG(Salary) AS AverageSalary,
    SUM(Salary) AS TotalSalary
FROM Consultants;


SELECT WardId, COUNT(*) AS PatientCount
FROM Patients
GROUP BY WardId
ORDER BY PatientCount DESC;


SELECT
    PatientId,
    SUM(TRY_CONVERT(DECIMAL(18,2), Dosage)) AS TotalQuantity
FROM DrugAdministrations
GROUP BY PatientId;


SELECT
    PatientId,
    COUNT(*) AS AdministrationCount
FROM DrugAdministrations
GROUP BY PatientId;


SELECT
    W.Id AS WardId,
    W.Name AS WardName,
    COUNT(P.Id) AS PatientCount
FROM Wards W
LEFT JOIN Patients P
    ON W.Id = P.WardId
GROUP BY W.Id, W.Name;


SELECT
    W.Id AS WardId,
    W.Name AS WardName,
    AVG(N.Salary) AS AverageSalary
FROM Wards W
LEFT JOIN Nurses N
    ON W.Id = N.ServesInWardId
GROUP BY W.Id, W.Name;


SELECT WardId, COUNT(*) AS PatientCount
FROM Patients
GROUP BY WardId
HAVING COUNT(*) > 3;


SELECT
    PatientId,
    COUNT(*) AS AdministrationCount
FROM DrugAdministrations
GROUP BY PatientId
HAVING COUNT(*) > 5;


SELECT *
FROM Consultants
WHERE Salary > (
    SELECT AVG(Salary)
    FROM Consultants
);


SELECT *
FROM Nurses
WHERE Salary > (
    SELECT AVG(Salary)
    FROM Nurses
);


SELECT *
FROM Patients
WHERE WardId IN (
    SELECT TOP 1 WITH TIES WardId
    FROM Patients
    GROUP BY WardId
    ORDER BY COUNT(*) DESC
);


SELECT *
FROM Consultants
WHERE Salary = (
    SELECT MAX(Salary)
    FROM Consultants
);


SELECT *
FROM Patients P
WHERE EXISTS (
    SELECT 1
    FROM DrugAdministrations DA
    WHERE DA.PatientId = P.Id
);


SELECT *
FROM Patients P
WHERE NOT EXISTS (
    SELECT 1
    FROM DrugAdministrations DA
    WHERE DA.PatientId = P.Id
);


SELECT
    P.Id,
    P.Name,
    COUNT(DA.PatientId) AS AdministrationCount
FROM Patients P
LEFT JOIN DrugAdministrations DA
    ON P.Id = DA.PatientId
GROUP BY P.Id, P.Name;


SELECT
    P.Id,
    P.Name,
    SUM(TRY_CONVERT(DECIMAL(18,2), DA.Dosage)) AS TotalQuantity
FROM Patients P
LEFT JOIN DrugAdministrations DA
    ON P.Id = DA.PatientId
GROUP BY P.Id, P.Name;


SELECT
    C.Id,
    C.Name,
    C.Salary
FROM Consultants C
CROSS JOIN (
    SELECT AVG(Salary) AS AverageSalary
    FROM Consultants
) AS AvgSalary
WHERE C.Salary > AvgSalary.AverageSalary;


SELECT PatientId, TotalQuantity
FROM (
    SELECT
        PatientId,
        SUM(TRY_CONVERT(DECIMAL(18,2), Dosage)) AS TotalQuantity
    FROM DrugAdministrations
    GROUP BY PatientId
) AS PatientTotals
WHERE TotalQuantity > (
    SELECT AVG(TotalQuantity)
    FROM (
        SELECT
            SUM(TRY_CONVERT(DECIMAL(18,2), Dosage)) AS TotalQuantity
        FROM DrugAdministrations
        GROUP BY PatientId
    ) AS AvgTotals
);


DROP TABLE IF EXISTS PatientBackup;

SELECT *
INTO PatientBackup
FROM Patients;


DROP TABLE IF EXISTS PatientBasicInfo;

SELECT Id, Name, DOB
INTO PatientBasicInfo
FROM Patients;


DROP TABLE IF EXISTS ConsultantSalaryReport;

SELECT Id, Name, Salary
INTO ConsultantSalaryReport
FROM Consultants;


DROP TABLE IF EXISTS PatientWardReport;

SELECT
    P.Id AS PatientId,
    P.Name AS PatientName,
    W.Name AS WardName
INTO PatientWardReport
FROM Patients P
LEFT JOIN Wards W
    ON P.WardId = W.Id;


DROP TABLE IF EXISTS PatientConsultantReport;

SELECT
    P.Id AS PatientId,
    P.Name AS PatientName,
    C.Id AS ConsultantId,
    C.Name AS ConsultantName
INTO PatientConsultantReport
FROM PatientConsultantAssignments PCA
INNER JOIN Patients P
    ON PCA.PatientId = P.Id
INNER JOIN Consultants C
    ON PCA.ConsultantId = C.Id;


DROP TABLE IF EXISTS HighSalaryConsultants;

SELECT *
INTO HighSalaryConsultants
FROM Consultants
WHERE Salary > 50000;


DROP TABLE IF EXISTS YoungPatients;

SELECT *
INTO YoungPatients
FROM Patients
WHERE DOB > '2000-01-01';


DROP TABLE IF EXISTS HighSalaryNurseReport;

SELECT
    N.Number,
    N.Name,
    N.Salary,
    W.Name AS WardName
INTO HighSalaryNurseReport
FROM Nurses N
INNER JOIN Wards W
    ON N.ServesInWardId = W.Id
WHERE N.Salary > 30000;


DROP TABLE IF EXISTS WardPatientSummary;

SELECT
    W.Id AS WardId,
    W.Name AS WardName,
    COUNT(P.Id) AS PatientCount
INTO WardPatientSummary
FROM Wards W
LEFT JOIN Patients P
    ON W.Id = P.WardId
GROUP BY W.Id, W.Name;


DROP TABLE IF EXISTS PatientMedicationSummary;

SELECT
    P.Id AS PatientId,
    P.Name AS PatientName,
    SUM(TRY_CONVERT(DECIMAL(18,2), DA.Dosage)) AS TotalQuantity
INTO PatientMedicationSummary
FROM Patients P
LEFT JOIN DrugAdministrations DA
    ON P.Id = DA.PatientId
GROUP BY P.Id, P.Name;

GO

CREATE OR ALTER FUNCTION CalculatePatientAge
(
    @DOB DATE
)
RETURNS INT
AS
BEGIN
    DECLARE @Age INT;

    SET @Age = DATEDIFF(YEAR, @DOB, GETDATE());

    IF DATEADD(YEAR, @Age, @DOB) > GETDATE()
        SET @Age = @Age - 1;

    RETURN @Age;
END;
GO


CREATE OR ALTER FUNCTION CalculateAnnualSalary
(
    @MonthlySalary DECIMAL(18,2)
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN @MonthlySalary * 12;
END;
GO


CREATE OR ALTER FUNCTION CalculateMedicationCost
(
    @Quantity DECIMAL(18,2),
    @UnitPrice DECIMAL(18,2)
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN @Quantity * @UnitPrice;
END;
GO


CREATE OR ALTER FUNCTION GetPatientsByWard
(
    @WardId INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT *
    FROM Patients
    WHERE WardId = @WardId
);
GO


CREATE OR ALTER FUNCTION GetConsultantsByMinimumSalary
(
    @MinimumSalary DECIMAL(18,2)
)
RETURNS TABLE
AS
RETURN
(
    SELECT *
    FROM Consultants
    WHERE Salary >= @MinimumSalary
);
GO


CREATE OR ALTER FUNCTION GetPatientsWithWard
(
    @WardId INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        P.Id AS PatientId,
        P.Name AS PatientName,
        W.Name AS WardName
    FROM Patients P
    INNER JOIN Wards W
        ON P.WardId = W.Id
    WHERE P.WardId = @WardId
);
GO


CREATE OR ALTER FUNCTION GetPatientsWithAge
(
    @MinimumAge INT
)
RETURNS @Patients TABLE
(
    Id INT,
    Name NVARCHAR(100),
    DOB DATE,
    Age INT
)
AS
BEGIN

    INSERT INTO @Patients
    SELECT
        Id,
        Name,
        DOB,
        dbo.CalculatePatientAge(DOB)
    FROM Patients
    WHERE dbo.CalculatePatientAge(DOB) >= @MinimumAge;

    RETURN;
END;
GO


CREATE OR ALTER FUNCTION GetPatientMedicationSummary
(
    @PatientId INT
)
RETURNS @MedicationSummary TABLE
(
    PatientId INT,
    TotalQuantity DECIMAL(18,2),
    AdministrationCount INT
)
AS
BEGIN

    INSERT INTO @MedicationSummary
    SELECT
        @PatientId,
        ISNULL(
            SUM(TRY_CONVERT(DECIMAL(18,2), Dosage)), 0
        ),
        COUNT(*)
    FROM DrugAdministrations
    WHERE PatientId = @PatientId;

    RETURN;
END;
GO


CREATE OR ALTER FUNCTION GetConsultantSalaryClassification
(
    @MinimumSalary DECIMAL(18,2)
)
RETURNS @Consultants TABLE
(
    Id INT,
    Name NVARCHAR(100),
    Salary DECIMAL(18,2),
    SalaryClassification NVARCHAR(50)
)
AS
BEGIN

    INSERT INTO @Consultants
    SELECT
        Id,
        Name,
        Salary,
        CASE
            WHEN Salary >= @MinimumSalary
                THEN 'High Salary'
            ELSE 'Low Salary'
        END
    FROM Consultants;

    RETURN;
END;
GO


SELECT
    P.Id AS PatientId,
    P.Name AS PatientName,
    COUNT(DA.PatientId) AS AdministrationCount,
    SUM(TRY_CONVERT(DECIMAL(18,2), DA.Dosage)) AS TotalQuantity,
    AVG(TRY_CONVERT(DECIMAL(18,2), DA.Dosage)) AS AverageQuantity
FROM Patients P
LEFT JOIN DrugAdministrations DA
    ON P.Id = DA.PatientId
GROUP BY P.Id, P.Name;


SELECT
    W.Id AS WardId,
    W.Name AS WardName,
    COUNT(P.Id) AS PatientCount
FROM Wards W
LEFT JOIN Patients P
    ON W.Id = P.WardId
GROUP BY W.Id, W.Name
HAVING COUNT(P.Id) > (
    SELECT AVG(PatientCount * 1.0)
    FROM (
        SELECT
            W2.Id,
            COUNT(P2.Id) AS PatientCount
        FROM Wards W2
        LEFT JOIN Patients P2
            ON W2.Id = P2.WardId
        GROUP BY W2.Id
    ) AS WardCounts
);


DROP TABLE IF EXISTS HighActivityPatientReport;

SELECT
    P.Id AS PatientId,
    P.Name AS PatientName,
    COUNT(DA.PatientId) AS AdministrationCount
INTO HighActivityPatientReport
FROM Patients P
INNER JOIN DrugAdministrations DA
    ON P.Id = DA.PatientId
GROUP BY P.Id, P.Name
HAVING COUNT(DA.PatientId) > 5;


DROP TABLE IF EXISTS ConsultantAnnualSalaryReport;

SELECT
    Name,
    Salary AS MonthlySalary,
    dbo.CalculateAnnualSalary(Salary) AS AnnualSalary
INTO ConsultantAnnualSalaryReport
FROM Consultants;


SELECT *
FROM dbo.GetConsultantsByMinimumSalary(50000)
WHERE Name LIKE 'A%';


SELECT *
FROM dbo.GetPatientsWithAge(30)
ORDER BY Age DESC;


SELECT
    P.Id AS PatientId,
    P.Name AS PatientName,
    W.Name AS WardName,
    dbo.CalculatePatientAge(P.DOB) AS PatientAge,
    COUNT(DA.PatientId) AS AdministrationCount,
    SUM(TRY_CONVERT(DECIMAL(18,2), DA.Dosage)) AS TotalQuantity
FROM Patients P
LEFT JOIN Wards W
    ON P.WardId = W.Id
LEFT JOIN DrugAdministrations DA
    ON P.Id = DA.PatientId
GROUP BY
    P.Id,
    P.Name,
    W.Name,
    P.DOB;
GO

-- Ass7


USE Hospital;
GO

CREATE OR ALTER PROCEDURE GetAllPatients
AS
BEGIN
    SELECT * FROM Patients;
END;
GO

CREATE OR ALTER PROCEDURE GetAllConsultants
AS
BEGIN
    SELECT Id, Name, Salary
    FROM Consultants;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientsWithWards
AS
BEGIN
    SELECT
        P.Id,
        P.Name,
        P.DOB,
        W.Name AS WardName
    FROM Patients P
    LEFT JOIN Wards W ON P.WardId = W.Id;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientById
    @PatientId INT
AS
BEGIN
    SELECT *
    FROM Patients
    WHERE Id = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE GetConsultantsByMinSalary
    @MinSalary DECIMAL(18,2)
AS
BEGIN
    SELECT *
    FROM Consultants
    WHERE Salary >= @MinSalary;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientsByWard
    @WardId INT
AS
BEGIN
    SELECT *
    FROM Patients
    WHERE WardId = @WardId;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientCount
    @TotalPatients INT OUTPUT
AS
BEGIN
    SELECT @TotalPatients = COUNT(*)
    FROM Patients;
END;
GO

CREATE OR ALTER PROCEDURE GetAverageConsultantSalary
    @AverageSalary DECIMAL(18,2) OUTPUT
AS
BEGIN
    SELECT @AverageSalary = AVG(Salary)
    FROM Consultants;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientMedicationQuantity
    @PatientId INT,
    @TotalQuantity DECIMAL(18,2) OUTPUT
AS
BEGIN
    SELECT @TotalQuantity =
        ISNULL(SUM(TRY_CONVERT(DECIMAL(18,2), Dosage)), 0)
    FROM DrugAdministrations
    WHERE PatientId = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE IncreaseSalary
    @Salary DECIMAL(18,2) OUTPUT,
    @Percentage DECIMAL(5,2)
AS
BEGIN
    SET @Salary = @Salary + (@Salary * @Percentage / 100);
END;
GO

CREATE OR ALTER PROCEDURE IncreaseMedicationQuantity
    @Quantity DECIMAL(18,2) OUTPUT,
    @AdditionalQuantity DECIMAL(18,2)
AS
BEGIN
    SET @Quantity = @Quantity + @AdditionalQuantity;
END;
GO

CREATE OR ALTER PROCEDURE ConvertMonthlyToAnnualSalary
    @MonthlySalary DECIMAL(18,2) OUTPUT
AS
BEGIN
    SET @MonthlySalary = @MonthlySalary * 12;
END;
GO

CREATE OR ALTER PROCEDURE InsertPatientWithErrorHandling
    @Id INT,
    @Name NVARCHAR(100),
    @DOB DATE,
    @WardId INT
AS
BEGIN
    BEGIN TRY
        INSERT INTO Patients (Id, Name, DOB, WardId)
        VALUES (@Id, @Name, @DOB, @WardId);
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE UpdateConsultantWithErrorHandling
    @Id INT,
    @Salary DECIMAL(18,2)
AS
BEGIN
    BEGIN TRY
        UPDATE Consultants
        SET Salary = @Salary
        WHERE Id = @Id;

        IF @@ROWCOUNT = 0
            THROW 50001, 'Consultant not found', 1;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE DeletePatientWithErrorHandling
    @PatientId INT
AS
BEGIN
    BEGIN TRY
        DELETE FROM Patients
        WHERE Id = @PatientId;

        IF @@ROWCOUNT = 0
            THROW 50002, 'Patient not found', 1;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE AddPatient
    @Id INT,
    @Name NVARCHAR(100),
    @DOB DATE,
    @WardId INT
AS
BEGIN
    INSERT INTO Patients (Id, Name, DOB, WardId)
    VALUES (@Id, @Name, @DOB, @WardId);
END;
GO

CREATE OR ALTER PROCEDURE AddConsultant
    @Id INT,
    @Name NVARCHAR(100),
    @Salary DECIMAL(18,2)
AS
BEGIN
    INSERT INTO Consultants (Id, Name, Salary)
    VALUES (@Id, @Name, @Salary);
END;
GO

CREATE OR ALTER PROCEDURE RecordMedicationAdministration
    @NurseId INT,
    @DrugCode INT,
    @PatientId INT,
    @Dosage NVARCHAR(100),
    @Date DATE,
    @Time TIME
AS
BEGIN
    INSERT INTO DrugAdministrations
        (NurseId, DrugCode, PatientId, Dosage, DATE, Time)
    VALUES
        (@NurseId, @DrugCode, @PatientId, @Dosage, @Date, @Time);
END;
GO

CREATE OR ALTER PROCEDURE UpdatePatientInformation
    @PatientId INT,
    @Name NVARCHAR(100),
    @DOB DATE,
    @WardId INT
AS
BEGIN
    UPDATE Patients
    SET Name = @Name,
        DOB = @DOB,
        WardId = @WardId
    WHERE Id = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE UpdateConsultantSalary
    @Id INT,
    @Salary DECIMAL(18,2)
AS
BEGIN
    UPDATE Consultants
    SET Salary = @Salary
    WHERE Id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE IncreaseNurseSalary
    @NurseId INT,
    @Percentage DECIMAL(5,2)
AS
BEGIN
    UPDATE Nurses
    SET Salary = Salary + (Salary * @Percentage / 100)
    WHERE Number = @NurseId;
END;
GO

CREATE OR ALTER PROCEDURE DeletePatient
    @PatientId INT
AS
BEGIN
    DELETE FROM Patients
    WHERE Id = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE DeleteConsultant
    @ConsultantId INT
AS
BEGIN
    DELETE FROM Consultants
    WHERE Id = @ConsultantId;
END;
GO

CREATE OR ALTER PROCEDURE DeleteMedicationAdministration
    @NurseId INT,
    @DrugCode INT,
    @PatientId INT,
    @Date DATE,
    @Time TIME
AS
BEGIN
    DELETE FROM DrugAdministrations
    WHERE NurseId = @NurseId
      AND DrugCode = @DrugCode
      AND PatientId = @PatientId
      AND DATE = @Date
      AND Time = @Time;
END;
GO


CREATE TABLE PatientsProcedureResult
(
    Id INT,
    Name NVARCHAR(100),
    DOB DATE,
    WardId INT
);
GO

INSERT INTO PatientsProcedureResult
EXEC GetAllPatients;
GO

CREATE TABLE HighSalaryConsultants
(
    Id INT,
    Name NVARCHAR(100),
    Salary DECIMAL(18,2)
);
GO

INSERT INTO HighSalaryConsultants
EXEC GetConsultantsByMinSalary @MinSalary = 50000;
GO

CREATE TABLE WardPatientsResult
(
    Id INT,
    Name NVARCHAR(100),
    DOB DATE,
    WardId INT
);
GO

INSERT INTO WardPatientsResult
EXEC GetPatientsByWard @WardId = 1;
GO



CREATE TABLE PatientAudit
(
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    PatientId INT,
    OperationType NVARCHAR(20),
    OperationDate DATETIME DEFAULT GETDATE()
);
GO

CREATE OR ALTER TRIGGER TR_Patient_AfterInsert
ON Patients
AFTER INSERT
AS
BEGIN
    INSERT INTO PatientAudit (PatientId, OperationType)
    SELECT Id, 'INSERT'
    FROM inserted;
END;
GO

CREATE TABLE ConsultantSalaryAudit
(
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    ConsultantId INT,
    OldSalary DECIMAL(18,2),
    NewSalary DECIMAL(18,2),
    OperationDate DATETIME DEFAULT GETDATE()
);
GO

CREATE OR ALTER TRIGGER TR_Consultant_SalaryAudit
ON Consultants
AFTER UPDATE
AS
BEGIN
    INSERT INTO ConsultantSalaryAudit
        (ConsultantId, OldSalary, NewSalary)
    SELECT
        D.Id,
        D.Salary,
        I.Salary
    FROM deleted D
    INNER JOIN inserted I ON D.Id = I.Id
    WHERE D.Salary <> I.Salary;
END;
GO

CREATE TABLE PatientWardAudit
(
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    PatientId INT,
    OldWardId INT,
    NewWardId INT,
    OperationDate DATETIME DEFAULT GETDATE()
);
GO

CREATE OR ALTER TRIGGER TR_Patient_WardAudit
ON Patients
AFTER UPDATE
AS
BEGIN
    INSERT INTO PatientWardAudit
        (PatientId, OldWardId, NewWardId)
    SELECT
        D.Id,
        D.WardId,
        I.WardId
    FROM deleted D
    INNER JOIN inserted I ON D.Id = I.Id
    WHERE
        ISNULL(D.WardId, -1) <> ISNULL(I.WardId, -1);
END;
GO

CREATE TABLE DeletedPatients
(
    Id INT,
    Name NVARCHAR(100),
    DOB DATE,
    WardId INT,
    DeletedDate DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE DeletedConsultants
(
    Id INT,
    Name NVARCHAR(100),
    Salary DECIMAL(18,2),
    DeletedDate DATETIME DEFAULT GETDATE()
);
GO

CREATE OR ALTER TRIGGER TR_Consultant_AfterDelete
ON Consultants
AFTER DELETE
AS
BEGIN
    INSERT INTO DeletedConsultants (Id, Name, Salary)
    SELECT Id, Name, Salary
    FROM deleted;
END;
GO

CREATE OR ALTER TRIGGER TR_Consultant_ShowSalaryChanges
ON Consultants
AFTER UPDATE
AS
BEGIN
    SELECT
        D.Id AS ConsultantId,
        D.Salary AS OldSalary,
        I.Salary AS NewSalary
    FROM deleted D
    INNER JOIN inserted I ON D.Id = I.Id
    WHERE D.Salary <> I.Salary;
END;
GO

CREATE OR ALTER TRIGGER TR_Patient_ShowWardChanges
ON Patients
AFTER UPDATE
AS
BEGIN
    SELECT
        D.Id AS PatientId,
        D.WardId AS OldWard,
        I.WardId AS NewWard
    FROM deleted D
    INNER JOIN inserted I ON D.Id = I.Id
    WHERE ISNULL(D.WardId, -1) <> ISNULL(I.WardId, -1);
END;
GO

INSERT INTO Patients (Id, Name, DOB, WardId)
VALUES
(9001, 'Patient One', '2000-01-01', 1),
(9002, 'Patient Two', '2001-02-02', 1),
(9003, 'Patient Three', '2002-03-03', 1);
GO


CREATE OR ALTER TRIGGER TR_Patient_ValidateInsert
ON Patients
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE WardId IS NULL)
    BEGIN
        THROW 50003, 'WardId cannot be NULL', 1;
    END;

    IF EXISTS (SELECT 1 FROM inserted WHERE DOB > CAST(GETDATE() AS DATE))
    BEGIN
        THROW 50004, 'Date of birth cannot be in the future', 1;
    END;

    INSERT INTO Patients (Id, Name, DOB, WardId)
    SELECT Id, Name, DOB, WardId
    FROM inserted;
END;
GO

CREATE OR ALTER TRIGGER TR_Consultant_PreventSalaryReduction
ON Consultants
INSTEAD OF UPDATE
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM inserted I
        INNER JOIN deleted D ON I.Id = D.Id
        WHERE I.Salary < D.Salary
    )
    BEGIN
        THROW 50005, 'Salary reduction is not allowed', 1;
    END;

    UPDATE C
    SET C.Name = I.Name,
        C.Salary = I.Salary
    FROM Consultants C
    INNER JOIN inserted I ON C.Id = I.Id;
END;
GO

CREATE OR ALTER TRIGGER TR_Patient_ControlUpdate
ON Patients
INSTEAD OF UPDATE
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM inserted I
        INNER JOIN deleted D ON I.Id = D.Id
        WHERE I.Id <> D.Id
    )
    BEGIN
        THROW 50006, 'Patient ID cannot be changed', 1;
    END;

    UPDATE P
    SET P.Name = I.Name,
        P.DOB = I.DOB,
        P.WardId = I.WardId
    FROM Patients P
    INNER JOIN inserted I ON P.Id = I.Id;
END;
GO

CREATE OR ALTER TRIGGER TR_Patient_PreventDelete
ON Patients
INSTEAD OF DELETE
AS
BEGIN
    THROW 50007, 'Patient deletion is not allowed', 1;
END;
GO


CREATE OR ALTER TRIGGER TR_Patient_ArchiveBeforeDelete
ON Patients
INSTEAD OF DELETE
AS
BEGIN
    INSERT INTO DeletedPatients (Id, Name, DOB, WardId)
    SELECT Id, Name, DOB, WardId
    FROM deleted;

    DELETE P
    FROM Patients P
    INNER JOIN deleted D ON P.Id = D.Id;
END;
GO




CREATE OR ALTER PROCEDURE AddPatientWithAudit
    @Id INT,
    @Name NVARCHAR(100),
    @DOB DATE,
    @WardId INT
AS
BEGIN
    INSERT INTO Patients (Id, Name, DOB, WardId)
    VALUES (@Id, @Name, @DOB, @WardId);
END;
GO

EXEC AddPatientWithAudit
    @Id = 9010,
    @Name = 'Test Patient',
    @DOB = '2000-01-01',
    @WardId = 1;
GO

CREATE OR ALTER PROCEDURE UpdateConsultantWithAudit
    @Id INT,
    @NewSalary DECIMAL(18,2)
AS
BEGIN
    UPDATE Consultants
    SET Salary = @NewSalary
    WHERE Id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE DeletePatientWithArchive
    @PatientId INT
AS
BEGIN
    DELETE FROM Patients
    WHERE Id = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE UpdatePatientWardAndAddMedication
    @PatientId INT,
    @WardId INT,
    @NurseId INT,
    @DrugCode INT,
    @Dosage NVARCHAR(100),
    @Date DATE,
    @Time TIME
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Patients
        SET WardId = @WardId
        WHERE Id = @PatientId;

        IF @@ROWCOUNT = 0
            THROW 50008, 'Patient not found', 1;

        INSERT INTO DrugAdministrations
            (NurseId, DrugCode, PatientId, Dosage, DATE, Time)
        VALUES
            (@NurseId, @DrugCode, @PatientId, @Dosage, @Date, @Time);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO



CREATE TABLE PatientModificationAudit
(
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    PatientId INT,
    OperationType NVARCHAR(20),
    OperationDate DATETIME DEFAULT GETDATE()
);
GO

CREATE OR ALTER TRIGGER TR_Patient_ModificationAudit
ON Patients
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    INSERT INTO PatientModificationAudit
        (PatientId, OperationType)

    SELECT Id, 'INSERT'
    FROM inserted I
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM deleted D
        WHERE D.Id = I.Id
    );

    INSERT INTO PatientModificationAudit
        (PatientId, OperationType)

    SELECT I.Id, 'UPDATE'
    FROM inserted I
    INNER JOIN deleted D ON I.Id = D.Id;

    INSERT INTO PatientModificationAudit
        (PatientId, OperationType)

    SELECT D.Id, 'DELETE'
    FROM deleted D
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM inserted I
        WHERE I.Id = D.Id
    );
END;
GO

