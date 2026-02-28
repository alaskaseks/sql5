﻿CREATE TABLE Faculties(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Departments(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE,
    Financing MONEY NOT NULL DEFAULT 0 CHECK(Financing >= 0),
    FacultyId INT NOT NULL FOREIGN KEY REFERENCES Faculties(Id),
    Building INT NOT NULL CHECK(Building BETWEEN 1 AND 5)
);

CREATE TABLE Groups(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(10) NOT NULL UNIQUE,
    Year INT NOT NULL CHECK(Year BETWEEN 1 AND 5),
    DepartmentId INT NOT NULL FOREIGN KEY REFERENCES Departments(Id)
);

CREATE TABLE Teachers(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(MAX) NOT NULL,
    Surname NVARCHAR(MAX) NOT NULL,
    Salary MONEY NOT NULL CHECK(Salary > 0),
    IsProfessor BIT NOT NULL DEFAULT 0
);

CREATE TABLE Subjects(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Lectures(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Date DATE NOT NULL CHECK(Date <= GETDATE()),
    SubjectId INT NOT NULL FOREIGN KEY REFERENCES Subjects(Id),
    TeacherId INT NOT NULL FOREIGN KEY REFERENCES Teachers(Id),
    LectureRoom NVARCHAR(MAX) NOT NULL
);

CREATE TABLE GroupsLectures(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    GroupId INT NOT NULL FOREIGN KEY REFERENCES Groups(Id),
    LectureId INT NOT NULL FOREIGN KEY REFERENCES Lectures(Id)
);

CREATE TABLE Students(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(MAX) NOT NULL,
    Surname NVARCHAR(MAX) NOT NULL,
    Rating INT NOT NULL CHECK(Rating BETWEEN 0 AND 5)
);

CREATE TABLE Curators(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(MAX) NOT NULL,
    Surname NVARCHAR(MAX) NOT NULL
);

CREATE TABLE GroupsCurators(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    GroupId INT NOT NULL FOREIGN KEY REFERENCES Groups(Id),
    CuratorId INT NOT NULL FOREIGN KEY REFERENCES Curators(Id)
);

CREATE TABLE GroupsStudents(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    GroupId INT NOT NULL FOREIGN KEY REFERENCES Groups(Id),
    StudentId INT NOT NULL FOREIGN KEY REFERENCES Students(Id)
);

INSERT INTO Faculties (Name) VALUES
('Engineering'), ('Natural Sciences'), ('Humanities'), ('Economics'), ('Medicine');

INSERT INTO Departments (Name, Financing, FacultyId, Building) VALUES
('Computer Science', 50000, 1, 1),
('Mathematics', 30000, 2, 1),
('Physics', 40000, 2, 2),
('Chemistry', 25000, 2, 3),
('Biology', 20000, 2, 3),
('Software Development', 60000, 1, 1);

INSERT INTO Groups (Name, Year, DepartmentId) VALUES
('A101',1,1),('B202',2,2),('C303',3,3),('D404',4,4),('E505',5,5),('D221',5,6);

INSERT INTO Teachers (Name, Surname, Salary, IsProfessor) VALUES
('Olena','Koval',15000,0),
('Ivan','Shevchenko',12000,1),
('Maria','Petrenko',10000,0),
('Andriy','Bondar',18000,1),
('Sergiy','Tkachenko',20000,1),
('Dave','McQueen',16000,0),
('Jack','Underhill',13000,0);

INSERT INTO Subjects (Name) VALUES
('Mathematics'),('Physics'),('Chemistry'),('Biology'),('Computer Science');

INSERT INTO Lectures (Date, SubjectId, TeacherId, LectureRoom) VALUES
('2026-02-01',1,2,'D201'),
('2026-02-02',2,4,'D201'),
('2026-02-03',3,3,'D202'),
('2026-02-04',4,1,'D203'),
('2026-02-05',5,6,'D204'),
('2026-02-06',1,7,'D201'),
('2026-02-07',2,6,'D202');

INSERT INTO GroupsLectures (GroupId, LectureId) VALUES
(1,1),(2,2),(3,3),(4,4),(5,5),(6,6),(5,7);

INSERT INTO Students (Name, Surname, Rating) VALUES
('Alex','Ivanov',4),('Olga','Petrova',5),('Nina','Kuznetsova',3),
('Dmytro','Shevchenko',2),('Ivan','Tkachenko',5),('Maria','Bondar',4);

INSERT INTO GroupsStudents (GroupId, StudentId) VALUES
(1,1),(1,2),(2,3),(3,4),(4,5),(5,6),(6,1),(6,2);

INSERT INTO Curators (Name, Surname) VALUES
('Oleg','Koval'),('Anna','Petrenko'),('Serhiy','Bondar');

INSERT INTO GroupsCurators (GroupId, CuratorId) VALUES
(1,1),(1,2),(5,3);

SELECT DISTINCT Building
FROM Departments
WHERE (SELECT SUM(Financing) FROM Departments d2 WHERE d2.Building=Departments.Building) > 100000;

SELECT Name
FROM Groups g
WHERE Year=5 AND DepartmentId=(SELECT Id FROM Departments WHERE Name='Software Development')
AND (SELECT COUNT(*) FROM GroupsLectures gl JOIN Lectures l ON gl.LectureId=l.Id WHERE gl.GroupId=g.Id AND l.Date BETWEEN '2026-02-01' AND '2026-02-07') > 10;

SELECT Name
FROM Groups
WHERE (SELECT AVG(Rating) FROM Students s JOIN GroupsStudents gs ON s.Id=gs.StudentId WHERE gs.GroupId=Groups.Id)
> (SELECT AVG(Rating) FROM Students s JOIN GroupsStudents gs ON s.Id=gs.StudentId WHERE gs.GroupId=(SELECT Id FROM Groups WHERE Name='D221'));

SELECT Name, Surname
FROM Teachers
WHERE Salary > (SELECT AVG(Salary) FROM Teachers WHERE IsProfessor=1);

SELECT g.Name
FROM Groups g
WHERE (SELECT COUNT(*) FROM GroupsCurators gc WHERE gc.GroupId=g.Id) > 1;

SELECT Name
FROM Groups
WHERE (SELECT AVG(Rating) FROM Students s JOIN GroupsStudents gs ON s.Id=gs.StudentId WHERE gs.GroupId=Groups.Id)
< (SELECT MIN(Rating) FROM Students s JOIN GroupsStudents gs ON s.Id=gs.StudentId WHERE gs.GroupId IN (SELECT Id FROM Groups WHERE Year=5));

SELECT Name
FROM Faculties f
WHERE (SELECT SUM(d.Financing) FROM Departments d WHERE d.FacultyId=f.Id) >
      (SELECT SUM(d.Financing) FROM Departments d JOIN Faculties f2 ON d.FacultyId=f2.Id WHERE f2.Name='Computer Science');

SELECT s.Name AS SubjectName, t.Name + ' ' + t.Surname AS TeacherFullName
FROM Lectures l
JOIN Subjects s ON l.SubjectId=s.Id
JOIN Teachers t ON l.TeacherId=t.Id
WHERE (SELECT COUNT(*) FROM Lectures l2 WHERE l2.SubjectId=l.SubjectId AND l2.TeacherId=l.TeacherId) =
      (SELECT MAX(Cnt) FROM (SELECT COUNT(*) AS Cnt FROM Lectures GROUP BY SubjectId, TeacherId) AS Sub);

SELECT Name
FROM Subjects
WHERE Id = (SELECT TOP 1 SubjectId FROM Lectures GROUP BY SubjectId ORDER BY COUNT(*) ASC);

SELECT 
(SELECT COUNT(*) FROM Students s JOIN GroupsStudents gs ON s.Id=gs.StudentId JOIN Groups g ON gs.GroupId=g.Id WHERE g.DepartmentId=(SELECT Id FROM Departments WHERE Name='Software Development')) AS StudentsCount,
(SELECT COUNT(DISTINCT l.SubjectId) FROM Lectures l JOIN GroupsLectures gl ON l.Id=gl.LectureId JOIN Groups g ON gl.GroupId=g.Id WHERE g.DepartmentId=(SELECT Id FROM Departments WHERE Name='Software Development')) AS SubjectsCount;