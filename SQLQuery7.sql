USE Academy5_hw7;
GO

--------------------------------------------------------------
IF OBJECT_ID('GroupsLectures', 'U') IS NOT NULL DROP TABLE GroupsLectures;
IF OBJECT_ID('Groups', 'U') IS NOT NULL DROP TABLE Groups;
IF OBJECT_ID('Departments', 'U') IS NOT NULL DROP TABLE Departments;
IF OBJECT_ID('Faculties', 'U') IS NOT NULL DROP TABLE Faculties;
IF OBJECT_ID('Lectures', 'U') IS NOT NULL DROP TABLE Lectures;
IF OBJECT_ID('Subjects', 'U') IS NOT NULL DROP TABLE Subjects;
IF OBJECT_ID('Teachers', 'U') IS NOT NULL DROP TABLE Teachers;
IF OBJECT_ID('Students', 'U') IS NOT NULL DROP TABLE Students;
GO
--------------------------------------------------------------
--------------------------------------------------------------
-- 7
CREATE TABLE Teachers(
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [name] NVARCHAR(MAX) NOT NULL 
        CONSTRAINT CK_Teachers_name_notEmpty CHECK ([name] <> ''),
    surname NVARCHAR(MAX) NOT NULL 
        CONSTRAINT CK_Teachers_surname_notEmpty CHECK (surname <> ''),
    salary MONEY NOT NULL 
        CONSTRAINT CK_Teachers_salary_positive CHECK (salary > 0)
);

-- 2
CREATE TABLE Faculties(
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [name] NVARCHAR(100) NOT NULL,
    CONSTRAINT CK_Faculties_name_notEmpty CHECK ([name] <> ''),
    CONSTRAINT UQ_Faculties_name_unique UNIQUE([name])
);

-- 1
CREATE TABLE Departments(
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    financing MONEY NOT NULL DEFAULT 0 
        CONSTRAINT CK_Departments_financing_positive CHECK (financing >= 0),
    [name] NVARCHAR(100) NOT NULL 
        CONSTRAINT CK_Departments_name_notEmpty CHECK ([name] <> '') 
        CONSTRAINT UQ_Departments_name_unique UNIQUE,
    facultyId INT NOT NULL 
        CONSTRAINT FK_Departments_FacultyId FOREIGN KEY REFERENCES Faculties(id)
);

-- 3
CREATE TABLE Groups(
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [name] NVARCHAR(10) NOT NULL 
        CONSTRAINT CK_Groups_name_notEmpty CHECK ([name] <> '') 
        CONSTRAINT UQ_Groups_name_unique UNIQUE,
    [year] INT NOT NULL 
        CONSTRAINT CK_Groups_year_range CHECK ([year] BETWEEN 1 AND 5),
    departmentId INT NOT NULL 
        CONSTRAINT FK_Groups_DepartmentId FOREIGN KEY REFERENCES Departments(id)
);

-- 6
CREATE TABLE Subjects(
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [name] NVARCHAR(100) NOT NULL 
        CONSTRAINT CK_Subjects_name_notEmpty CHECK ([name] <> '') 
        CONSTRAINT UQ_Subjects_name_unique UNIQUE
);

-- 5
CREATE TABLE Lectures(
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [dayOfWeek] INT NOT NULL 
        CONSTRAINT CK_Lectures_dayOfWeek_range CHECK ([dayOfWeek] BETWEEN 1 AND 7),
    lectureRoom NVARCHAR(MAX) NOT NULL 
        CONSTRAINT CK_Lectures_lectureRoom_notEmpty CHECK (lectureRoom <> ''),
    subjectId INT NOT NULL 
        CONSTRAINT FK_Lectures_SubjectId FOREIGN KEY (subjectId) REFERENCES Subjects(id),
    teacherId INT NOT NULL 
        CONSTRAINT FK_Lectures_TeacherId FOREIGN KEY REFERENCES Teachers(id)
);

-- 4
CREATE TABLE GroupsLectures(
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    groupId INT NOT NULL 
        CONSTRAINT FK_GroupsLectures_GroupId FOREIGN KEY REFERENCES Groups(id),
    lectureId INT NOT NULL 
        CONSTRAINT FK_GroupsLectures_LectureId FOREIGN KEY REFERENCES Lectures(id)
);

-- another table for some queries with students
CREATE TABLE Students(
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    firstName NVARCHAR(50) NOT NULL,
    lastName NVARCHAR(50) NOT NULL,
    groupId INT NOT NULL,
		CONSTRAINT FK_Students_GroupId FOREIGN KEY (groupId) REFERENCES Groups(id)
);
GO
--------------------------------------------------------------
------------------------Requests-------------------------------
----Вывести количество преподавателей кафедры "Software Development".
-- Teachers Departments
SELECT
	COUNT(DISTINCT t.id) as CountTeachers
FROM Teachers t
JOIN Lectures l ON l.teacherId = t.id
JOIN GroupsLectures gl ON gl.lectureId = l.id
JOIN Groups g ON gl.groupId = g.id
JOIN Departments d ON g.departmentId = d.id
WHERE d.[name] = 'Software Development'

--Вывести количество лекций, которые читает преподаватель Dave McQueen.
-- Lectures Teachers
SELECT
	COUNT(DISTINCT l.id) as LecturesCount
FROM Lectures l
JOIN Teachers t ON l.teacherId = t.id
WHERE t.[name] = 'Dave' 
	AND t.surname = 'McQueen'

--Вывести количество занятий, проводимых в аудитории «D201».
-- Lectures 
SELECT
	COUNT(*) as LecturesCount
FROM Lectures
WHERE lectureRoom = 'D201'

--Вывести названия аудиторий и количество проводимых в них лекций.
-- Lectures 
SELECT
	lectureRoom,
	COUNT(*) LecturesCount
FROM Lectures
GROUP BY lectureRoom
	
--Вывести количество студентов, посещающих лекции преподавателя Jack Underhill.
-- Groups ?  Lectures Teachers
SELECT
    COUNT(DISTINCT gl.groupId) AS GroupsCount
FROM Teachers t
JOIN Lectures l ON l.teacherId = t.id
JOIN GroupsLectures gl ON gl.lectureId = l.id
WHERE t.[name] = 'Jack'
	AND t.surname = 'Underhill';

--Вывести среднюю ставку преподавателей факультета Computer Science.
-- Teachers --- Faculties
SELECT
	AVG(t.salary) AverageSalary
FROM Teachers t
JOIN Lectures l ON l.teacherId = t.id
JOIN GroupsLectures gl ON gl.lectureId = l.id
JOIN Groups g ON gl.groupId = g.id
JOIN Departments d ON g.departmentId = d.id
JOIN Faculties f ON d.facultyId = f.id
WHERE f.[name] = 'Computer Science'

--Вывести минимальное и максимальное количество студентов из всех групп.
-- Students
SELECT
    MIN(StudentCount) MinStudents,
    MAX(StudentCount) MaxStudents
FROM (
    SELECT COUNT(*) StudentCount
    FROM Students
    GROUP BY groupId
) AS StudentCounts;

--Вывести минимальное и максимальное количество лекций, которые читают преподаватели.
-- Lectures Teachers
SELECT
	MIN(LecturesCount) MinLectures ,
	MAX(LecturesCount) MaxLectures
FROM (
	SELECT COUNT(*) LecturesCount
	FROM Lectures
	GROUP BY teacherId
) AS LectureCounts


--Вывести средний фонд финансирования кафедр.
-- Departments
SELECT 
    AVG(financing) AverageFunding
FROM Departments;


--Вывести полные имена преподавателей и количество читаемых дисциплин.
-- Teachers --- Subjects
SELECT
    t.[name] + ' ' + t.surname as FullName,
    COUNT(DISTINCT l.subjectId) as SubjectsCount
FROM Teachers t
JOIN Lectures l ON l.teacherId = t.id
GROUP BY t.id, t.[name], t.surname;

--Вывести количество лекций ежедневно в течение недели.
--Lectures
SELECT
    [dayOfWeek],
    COUNT(*) LecturesCount
FROM Lectures
GROUP BY [dayOfWeek]
ORDER BY [dayOfWeek];

--Вывести номера аудиторий и количество кафедр, чьи лекции читаются.
-- Lectures --- Departments 
SELECT
    l.lectureRoom,
    COUNT(DISTINCT g.departmentId) DepartmentsCount
FROM Lectures l
JOIN GroupsLectures gl ON gl.lectureId = l.id
JOIN Groups g ON gl.groupId = g.id
GROUP BY l.lectureRoom
ORDER BY l.lectureRoom;


--Вывести названия факультетов и количество дисциплин, которые на них читаются.
--Faculties Deparments Lectures
SELECT
    f.[name] as FacultyName,
    COUNT(DISTINCT l.subjectId) as SubjectsCount
FROM Faculties f
JOIN Departments d ON d.facultyId = f.id
JOIN Groups g ON g.departmentId = d.id
JOIN GroupsLectures gl ON gl.groupId = g.id
JOIN Lectures l ON l.id = gl.lectureId
GROUP BY f.[name]
ORDER BY f.[name];

--Вывести количество лекций каждой паре преподаватель-аудитория.
SELECT
    t.[name] + ' ' + t.surname as FullName,
    l.lectureRoom,
    COUNT(*) AS LecturesCount
FROM Lectures l
JOIN Teachers t ON l.teacherId = t.id
GROUP BY t.id, t.[name], t.surname, l.lectureRoom
ORDER BY t.[name], t.surname, l.lectureRoom;



