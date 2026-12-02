/*
-----------------------------------------------------------------------------
Programmer’s Name: Dallas Sutton
Course: CSCI 2020 Section Number: 001
Creation Date: 11/30/2026 Date of Last Modification: 12/2/2026
E-mail Address:suttoncr@etsu.edu
-----------------------------------------------------------------------------
Purpose -
Semester Project 5
-----------------------------------------------------------------------------
Identifier dictionary -
        Not Applicable
-----------------------------------------------------------------------------
Notes and Assumptions – 
-----------------------------------------------------------------------------
*/
CREATE TABLE Plant (
    PlantNumber NUMBER(5) NOT NULL,
    PlantName VARCHAR(50),
    Budget NUMBER(11,2),
    ManagerNumber NUMBER(8), -- this needs to be a FK after the employee table has been created
    CONSTRAINT PK_Plant PRIMARY KEY (PlantNumber)
);

CREATE TABLE Building (
    BuildingNumber NUMBER(3),
    BuildingName VARCHAR(50),
    PlantNumber NUMBER(5),
    CONSTRAINT PK_Building PRIMARY KEY (BuildingNumber),
    CONSTRAINT FK_BuildingPlant FOREIGN KEY (PlantNumber)
        REFERENCES Plant(PlantNumber)
);

CREATE TABLE Project (
    ProjectNumber NUMBER(8) NOT NULL,
    ProjectName VARCHAR(50),
    Location VARCHAR(50),
    PlantNumber NUMBER(5) NOT NULL,
    CONSTRAINT PK__Project PRIMARY KEY (ProjectNumber),
    CONSTRAINT FK_ProjectPlant FOREIGN KEY (PlantNumber)
        REFERENCES Plant(PlantNumber)
);

CREATE TABLE Employee (
    EmployeeNumber NUMBER(8) NOT NULL,
    FirstName VARCHAR2(20),
    LastName VARCHAR2(50),
    StreetLine1 VARCHAR2(50),
    StreetLine2 VARCHAR2(20),
    City VARCHAR2(50),
    State VARCHAR2(2),
    Postal NUMBER(5),
    Gender CHAR,
    DateHired DATE,
    Salary NUMBER(8,2),
    SupervisorNumber NUMBER(8) NOT NULL,
    PlantNumber NUMBER(5) NOT NULL,
    CONSTRAINT PK_EmployeeNumber PRIMARY KEY (EmployeeNumber)--,
    --CONSTRAINT FK_EmployeePlant FOREIGN KEY (PlantNumber)
        --REFERENCES Plant(PlantNumber),
    --CONSTRAINT FK_Supervisor FOREIGN KEY (SupervisorNumber) --these constraints are added after dummy items have been inserted.
        --REFERENCES Employee(EmployeeNumber)                 --i couldnt think of another way to insert values later on
);
INSERT INTO Plant 
    VALUES (0, 'dummy', 0, 0); --dummy plant row, same logic as below
INSERT INTO Employee
    VALUES (0, 'dummy', null, null, null, null, null, null, null, null, null, 0, 0); 
    --a dummy employee row for managers and supervisors to be assigned too temporarily. They would hopefully only use 'dummy' to 
    --insert all the supervisors and then insert the rest of the employees.


ALTER TABLE Employee ADD (CONSTRAINT FK_EmployeePlant FOREIGN KEY (PlantNumber)
        REFERENCES Plant(PlantNumber),
    CONSTRAINT FK_Supervisor FOREIGN KEY (SupervisorNumber)
        REFERENCES Employee(EmployeeNumber));

CREATE TABLE Manager (
    ManagerNumber NUMBER(8) NOT NULL,
    ManagerStartDate DATE,
    CONSTRAINT PK_Manager PRIMARY KEY (ManagerNumber),
    CONSTRAINT FK_Manager FOREIGN KEY (ManagerNumber)
        REFERENCES Employee(EmployeeNumber)
);

CREATE TABLE Job (
    EmployeeNumber NUMBER(8),
    ProjectNumber NUMBER(8),
    CONSTRAINT PK_Job PRIMARY KEY (EmployeeNumber, ProjectNumber),
    CONSTRAINT FK_JobEmployeeNumber FOREIGN KEY (EmployeeNumber)
        REFERENCES Employee(EmployeeNumber),
    CONSTRAINT FK_JobProjectNumber FOREIGN KEY (ProjectNumber)
        REFERENCES Project(ProjectNumber)
);

CREATE TABLE Dependent (
    DependentEmployeeNumber NUMBER(8) NOT NULL,
    DependentFirstName VARCHAR2(20) NOT NULL,
    DependentLastName VARCHAR2(50) NOT NULL,
    Relationship VARCHAR2(30),
    BirthDate DATE,
    Gender CHAR,
    CONSTRAINT PK_Dependent PRIMARY KEY (DependentEmployeeNumber, DependentFirstName, DependentLastName),
    CONSTRAINT FK_DependentEmployeeNumber FOREIGN KEY (DependentEmployeeNumber)
        REFERENCES Employee(EmployeeNumber)
);

CREATE TABLE BCUAccount (
    -- these three values are in both dependent and employee accounts
    AccountNumber NUMBER(8) NOT NULL,
    AccountType CHAR NOT NULL,
    Balance NUMBER(11,2) DEFAULT 0, 
    -- employee account values
    EmployeeNumber NUMBER(8),
    FirstName VARCHAR2(20),
    LastName VARCHAR2(50),
    -- dependent account values
    DependentEmployeeNumber NUMBER(8),
    DependentFirstName VARCHAR2(20),
    DependentLastName VARCHAR2(50),

    CONSTRAINT PK_AccountInfo PRIMARY KEY (AccountNumber, AccountType),
    -- constraints for checking 
    CONSTRAINT CHK_AccountType CHECK (AccountType IN ('E', 'D')), -- E for employee, D for dependent
    -- checking constraints
    CONSTRAINT CHK_AccountEmployee CHECK (AccountType != 'E' OR EmployeeNumber IS NOT NULL),
    CONSTRAINT CHK_AccountDependent CHECK (AccountType != 'D' OR 
    DependentEmployeeNumber IS NOT NULL AND
    DependentFirstName IS NOT NULL AND
    DependentLastName IS NOT NULL AND
    EmployeeNumber IS NULL
    ),

    
    CONSTRAINT FK_AccountEmployee FOREIGN KEY (EmployeeNumber)
        REFERENCES Employee(EmployeeNumber),
    CONSTRAINT FK_AccountDependent FOREIGN KEY (DependentEmployeeNumber, DependentFirstName, DependentLastName)
        REFERENCES Dependent(DependentEmployeeNumber, DependentFirstName, DependentLastName)
);

-- CREATE TABLE BCUAccountEmployees ( --I did this and the next table b4 i realized there needed to be one single table. oops.
--     AccountNumber NUMBER(8) NOT NULL,
--     AccountType CHAR NOT NULL,
--     Balance NUMBER(11,2), 
--     EmployeeNumber NUMBER(8) NOT NULL,
--     CONSTRAINT PK_BCUAccountEmployee PRIMARY KEY (AccountNumber, AccountType),
--     CONSTRAINT FK_BCUAccountEmployee FOREIGN KEY (EmployeeNumber)
--         REFERENCES Employee(EmployeeNumber)
-- );

-- CREATE TABLE BCUAccountDependent ( --Same as above.
--     AccountNumber NUMBER(8) NOT NULL,
--     AccountType CHAR NOT NULL,
--     Balance NUMBER(11,2),
--     DependentEmployeeNumber NUMBER(8) NOT NULL,
--     DependentFirstName VARCHAR2(20) NOT NULL,
--     DependentLastName VARCHAR2(50) NOT NULL,
--     CONSTRAINT PK_BCUAccountDependent PRIMARY KEY (AccountNumber, AccountType, DependentEmployeeNumber, DependentFirstName, DependentLastName),
--     CONSTRAINT FK_BCUAccountDependent FOREIGN KEY (DependentEmployeeNumber, DependentFirstName, DependentLastName)
--         REFERENCES Dependent(DependentEmployeeNumber, DependentFirstName, DependentLastName)
-- );

CREATE TABLE Hobby (
    HobbyName VARCHAR(50) NOT NULL,
    Activity VARCHAR(50),
    CONSTRAINT PK_Hobby PRIMARY KEY (HobbyName)
);

CREATE TABLE Participation (
    HobbyName VARCHAR(50) NOT NULL,
    DependentEmployeeNumber NUMBER(8) NOT NULL, 
    DependentFirstName VARCHAR2(20) NOT NULL,
    DependentLastName VARCHAR2(50) NOT NULL,
    AnnualCost NUMBER(8,2),
    HoursPerWeek NUMBER(2),
    CONSTRAINT PK_Participation PRIMARY KEY (HobbyName, DependentEmployeeNumber, DependentFirstName, DependentLastName),
    CONSTRAINT FK_ParticipationHobby FOREIGN KEY (HobbyName)
        REFERENCES Hobby(HobbyName),
    CONSTRAINT FK_ParticipationDependent FOREIGN KEY (DependentEmployeeNumber, DependentFirstName, DependentLastName)
    REFERENCES Dependent(DependentEmployeeNumber, DependentFirstName, DependentLastName)
);

-- adding the plant manager stuff
ALTER TABLE Plant ADD (CONSTRAINT FK_PlantManager FOREIGN KEY (ManagerNumber)
    REFERENCES Employee(EmployeeNumber));
-- index dropping for testing 
/*
DROP INDEX IDX_BCU_Dependent;
DROP INDEX IDX_BCU_Employee;
DROP INDEX IDX_BuildingName;
DROP INDEX IDX_Building_Plant;
DROP INDEX IDX_Dependent_Employee;
DROP INDEX IDX_DependentName;
DROP INDEX IDX_EmployeeName;
DROP INDEX IDX_EmployeeAddress;
DROP INDEX IDX_Employee_Supervisor;
DROP INDEX IDX_Employee_Plant;
DROP INDEX IDX_Job_Employee;
DROP INDEX IDX_Job_Project;
DROP INDEX IDX_Manager_Employee;
DROP INDEX IDX_Participation_Dependent;
DROP INDEX IDX_Participation_Hobby;
DROP INDEX IDX_PlantName;
DROP INDEX IDX_Plant_Manager;
DROP INDEX IDX_ProjectName;
DROP INDEX IDX_Project_Plant; */

-- STEP 3
-- BCUAccount
CREATE INDEX IDX_BCU_Dependent ON BCUAccount(DependentEmployeeNumber, DependentFirstName, DependentLastName);
CREATE INDEX IDX_BCU_Employee ON BCUAccount(FirstName, LastName);

-- Building 
CREATE INDEX IDX_BuildingName ON Building(BuildingName, BuildingNumber);
CREATE INDEX IDX_Building_Plant ON Building(BuildingName, PlantNumber);

-- Dependent 
CREATE INDEX IDX_Dependent_Employee ON Dependent(DependentEmployeeNumber, DependentFirstName, DependentLastName, Relationship);
CREATE INDEX IDX_DependentName ON Dependent(DependentFirstName, DependentLastName);

-- Employee
CREATE INDEX IDX_EmployeeName ON Employee(FirstName, LastName);
CREATE INDEX IDX_EmployeeAddress ON Employee(StreetLine1, StreetLine2, City, State, Postal);
CREATE INDEX IDX_Employee_Supervisor ON Employee(EmployeeNumber, FirstName, LastName, SupervisorNumber);
CREATE INDEX IDX_Employee_Plant ON Employee(EmployeeNumber, FirstName, LastName, PlantNumber);

-- Job 
CREATE INDEX IDX_Job_Employee ON Job(EmployeeNumber);
CREATE INDEX IDX_Job_Project ON Job(ProjectNumber);

-- Manager
CREATE INDEX IDX_Manager_Employee ON Manager(ManagerNumber, ManagerStartDate);

-- Participation
CREATE INDEX IDX_Participation_Dependent ON Participation(DependentEmployeeNumber, DependentFirstName, DependentLastName);
CREATE INDEX IDX_Participation_Hobby ON Participation(HobbyName, AnnualCost, HoursPerWeek);

-- Plant
CREATE INDEX IDX_PlantName ON Plant(PlantName, PlantNumber);
CREATE INDEX IDX_Plant_Manager ON Plant(ManagerNumber, PlantName, PlantNumber);

-- Project
CREATE INDEX IDX_ProjectName ON Project(ProjectName, ProjectNumber);
CREATE INDEX IDX_Project_Plant ON Project(ProjectName, PlantNumber);

INSERT INTO Plant
    VALUES (1, 'Plant', 0, 0);
    
INSERT INTO Building
    VALUES (1, 'Building', 1);

INSERT INTO Project
    VALUES (1, 'ProjectName', 'ProjectLocal', 1);

INSERT INTO Employee
    VALUES (1, 'Dallas', 'Sutton', 'Address', null, 'City', 'NC', 27200, null, TO_DATE('24/11/2026', 'DD/MM/YYYY'), 1000.00, 1, 1);

INSERT INTO Manager
    VALUES (1, TO_DATE('24/11/2026', 'dd/mm/yyyy'));

UPDATE Plant
    SET ManagerNumber = 1
    WHERE   PlantNumber = 1;

INSERT INTO Job 
    VALUES (1, 1);

INSERT INTO Dependent
    VALUES (1, 'My', 'Dog', null, TO_DATE('01/01/2013', 'DD/MM/YYYY'), 'M');

INSERT INTO BCUAccount (AccountNumber, AccountType, Balance, EmployeeNumber, FirstName, LastName)
    VALUES (1, 'E', 0.00, 1, 'Dallas', 'Sutton');

INSERT INTO BCUAccount (AccountNumber, AccountType, Balance, DependentEmployeeNumber, DependentFirstName, DependentLastName)
    VALUES (2, 'D', 100000.00, 1, 'My', 'Dog');

INSERT INTO Hobby
    VALUES ('Swimming', 'The activity is swimming in a pool.');

INSERT INTO Participation
    VALUES ('Swimming', 1, 'My', 'Dog', 100.00, 8);

UPDATE Plant
    SET PlantName = 'ETSU Physical Plant', Budget = 1000000
    WHERE PlantNumber = 1;

-- deleting etsu physical plant now, since i made a dummy plant and employee i can just assign the building, project, and employee
-- to the dummy plant temporarily. I'm assuming that plant '0' doesnt exist, and that bearcat inc would regularly check the 
-- database to make sure everyone was assigned to an actual plant and not plant 0, or that plants had actual managers not 
-- employee 'dummy' with id of 0
UPDATE Building
    SET PlantNumber = 0
    WHERE PlantNumber = 1;

UPDATE Project
    SET PlantNumber = 0
    WHERE PlantNumber = 1;

UPDATE Employee
    SET PlantNumber = 0
    WHERE PlantNumber = 1;

DELETE FROM Plant 
    WHERE PlantName = 'ETSU Physical Plant';

SELECT COUNT(*) FROM BCUAccount;    --2
SELECT COUNT(*) FROM Building;      --1
SELECT COUNT(*) FROM Dependent;     --1
SELECT COUNT(*) FROM Employee;      --2
SELECT COUNT(*) FROM Hobby;         --1
SELECT COUNT(*) FROM Job;           --1
SELECT COUNT(*) FROM Manager;       --1
SELECT COUNT(*) FROM Participation; --1
SELECT COUNT(*) FROM Plant;         --1
SELECT COUNT(*) FROM Project;       --1

-- section D
SELECT 
    employee.EmployeeNumber AS Employee_ID,
    employee.FirstName || ' ' || employee.LastName AS Employee_Name,
    plant.PlantName AS Plant_Name
    FROM Employee Employee
    LEFT JOIN Plant Plant
    ON employee.PlantNumber = plant.PlantNumber;

SELECT 
    plant.PlantNumber AS Plant_ID,
    plant.PlantName AS Plant_Name,
    COUNT(employee.EmployeeNumber) AS Employee_Count
    FROM Plant Plant
    LEFT JOIN Employee Employee
    ON employee.PlantNumber = plant.PlantNumber
    WHERE plant.PlantNumber = employee.PlantNumber
    GROUP BY 
        plant.PlantNumber,
        plant.PlantName
    ORDER BY plant.PlantNumber;

SELECT 
    employee.EmployeeNumber AS Employee_ID,
    employee.FirstName || ' ' || employee.LastName AS Employee_Name,
    project.ProjectNumber AS Project_ID,
    project.ProjectName AS Project_Name,
    project.Location AS Project_Location
    FROM Employee Employee
    JOIN Job Job
    ON job.EmployeeNumber = employee.EmployeeNumber
    JOIN Project Project
    ON project.ProjectNumber = job.ProjectNumber
    ORDER BY 
        project.ProjectName, 
        employee.LastName, 
        employee.FirstName, 
        employee.EmployeeNumber;

SELECT 
    employee.EmployeeNumber AS Employee_ID,
    employee.FirstName || ' ' || employee.LastName AS Employee_Name
    FROM Employee Employee
    LEFT JOIN BCUAccount bcu 
    ON bcu.EmployeeNumber = employee.EmployeeNumber
    WHERE bcu.EmployeeNumber IS NULL;

SELECT 
    hobby.HobbyName AS Hobby_Name,
    COUNT(participation.DependentEmployeeNumber) AS Participant_Count,
    SUM(participation.AnnualCost) AS TOTAL_ANNUAL_COST
    FROM Participation Participation
    JOIN Hobby Hobby
    ON participation.HobbyName = hobby.HobbyName
    GROUP BY participation.AnnualCost, hobby.HobbyName
    ORDER BY 
        COUNT(participation.DependentEmployeeNumber) DESC, hobby.HobbyName ASC;

CREATE VIEW employee_directory AS
SELECT 
    employee.EmployeeNumber AS Employee_ID,
    employee.FirstName AS First_Name,
    employee.LastName AS Last_Name,
    employee.StreetLine1 AS StreetLine1,
    employee.StreetLine2 AS StreetLine2,
    employee.City,
    employee.State,
    employee.Postal,
    plant.PlantName AS Plant_Name
    FROM Employee Employee
    LEFT JOIN Plant Plant
    ON employee.PlantNumber = plant.PlantNumber;

CREATE VIEW current_project_assignments AS
SELECT 
    employee.EmployeeNumber AS Employee_ID,
    employee.FirstName AS First_Name,
    employee.LastName AS Last_Name,
    plant.PlantName AS Plant_Name,
    project.ProjectName AS Project_Name,
    project.Location
    FROM Employee Employee
    JOIN Plant Plant
    ON employee.PlantNumber = plant.PlantNumber
    JOIN Project Project
    ON project.PlantNumber = plant.PlantNumber;