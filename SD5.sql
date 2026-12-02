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