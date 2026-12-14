-- Worked solutions. Select the Students demo database and run Students.sql.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Students database before running this file.

-- Students | Advanced SQL Queries
-- Run this file after loading Students.sql.

-- One table with one grouping column

-- Exercise 01. Count how many lectures are offered in each semester.
-- Return: Semester, Lectures.
SELECT Semester, COUNT(Name) AS Lectures
FROM Events
GROUP BY Semester
ORDER BY Semester;
-- Expected result with the demo data (4 rows)
-- Semester | Lectures
-- ss26 | 5
-- ss27 | 5
-- ws25 | 5
-- ws26 | 5

-- Exercise 02. Calculate the average recorded grade per semester to two decimal places.
-- Return: Semester, Average grade.
SELECT Semester, CAST(AVG(Grade) AS decimal(4, 2)) AS "Average grade"
FROM Student_in_Event
GROUP BY Semester
ORDER BY Semester;
-- Expected result with the demo data (4 rows)
-- Semester | Average grade
-- ss26 | 2.77
-- ss27 | 2.59
-- ws25 | 2.73
-- ws26 | 2.78

-- COUNT(Grade) counts only recorded grades.
-- Exercise 03. Count recorded grades for each lecture name. A NULL grade must not increase the
-- count.
-- Return: Lecture, Recorded grades.
SELECT Event AS Lecture, COUNT(Grade) AS "Recorded grades"
FROM Student_in_Event
GROUP BY Event
ORDER BY "Recorded grades", Event;
-- Expected result with the demo data (20 rows)
-- Lecture | Recorded grades
-- Applied Cryptography | 0
-- Data Visualization | 0
-- Databases II | 2
-- Web Development | 2
-- Distributed Systems | 3
-- Programming I | 3
-- Cloud Computing | 4
-- Linear Algebra | 4
-- Project Management | 4
-- Software Engineering | 4
-- Computer Networks | 5
-- Databases I | 5
-- Programming II | 5
-- Operating Systems | 6
-- Statistics | 6
-- Computer Graphics | 7
-- Machine Learning | 7
-- Human-Computer Interaction | 8
-- IT Security | 8
-- Mathematics I | 10

-- Aggregation after a join

-- Exercise 04. Join lecturers to lectures and count how many lectures each teaching lecturer has.
-- Return: Lecturer, Lectures.
SELECT l.Name AS Lecturer, COUNT(e.Name) AS Lectures
FROM Lecturers AS l
INNER JOIN Events AS e ON e.Lecturer = l.Name
GROUP BY l.Name
ORDER BY Lectures DESC, l.Name;
-- Expected result with the demo data (12 rows)
-- Lecturer | Lectures
-- Tobias Baum | 3
-- Viktor Engel | 3
-- Leyla Can | 2
-- Mara Dietz | 2
-- Nina Adler | 2
-- Samira Ilhan | 2
-- Hannah Frey | 1
-- Jan Gross | 1
-- Klara Kern | 1
-- Lara Hahn | 1
-- Peter Jost | 1
-- Sven Lenz | 1

-- Exercise 05. Show enrollment count, recorded-grade count, and average recorded grade for each
-- lecturer and semester. Join lecturers, lectures, and enrollments.
-- Return: Lecturer, Semester, Enrollments, Recorded grades, Average grade.
SELECT l.Name AS Lecturer, e.Semester,
       COUNT(b.id) AS Enrollments, COUNT(b.Grade) AS "Recorded grades",
       CAST(AVG(b.Grade) AS decimal(4, 2)) AS "Average grade"
FROM Lecturers AS l
INNER JOIN Events AS e ON e.Lecturer = l.Name
INNER JOIN Student_in_Event AS b ON b.Event = e.Name AND b.Semester = e.Semester
GROUP BY l.Name, e.Semester
ORDER BY l.Name, e.Semester;
-- Expected result with the demo data (18 rows)
-- Lecturer | Semester | Enrollments | Recorded grades | Average grade
-- Hannah Frey | ws26 | 6 | 4 | 2.58
-- Jan Gross | ws25 | 7 | 6 | 2.88
-- Klara Kern | ws26 | 4 | 4 | 3.10
-- Lara Hahn | ss26 | 9 | 7 | 2.61
-- Leyla Can | ss27 | 5 | 4 | 1.90
-- Leyla Can | ws26 | 13 | 10 | 2.49
-- Mara Dietz | ws25 | 11 | 9 | 2.67
-- Nina Adler | ss26 | 3 | 2 | 1.50
-- Nina Adler | ws25 | 7 | 5 | 2.26
-- Peter Jost | ss27 | 4 | 4 | 2.90
-- Samira Ilhan | ws25 | 8 | 8 | 2.98
-- Samira Ilhan | ws26 | 8 | 7 | 2.74
-- Sven Lenz | ss27 | 5 | 0 | NULL
-- Tobias Baum | ss26 | 4 | 3 | 3.23
-- Tobias Baum | ss27 | 3 | 2 | 3.35
-- Tobias Baum | ws26 | 6 | 5 | 3.34
-- Viktor Engel | ss26 | 13 | 5 | 3.22
-- Viktor Engel | ss27 | 10 | 8 | 2.60

-- Nested aggregation: give each student with a recorded grade the same weight.
-- Exercise 06. Average the grades for each graded student, then average those student means so
-- that every graded student has equal weight.
-- Return: Average of student grade averages.
WITH RECURSIVE GradesPerStudent AS (
    SELECT Student, AVG(CAST(Grade AS decimal(10, 4))) AS AverageGrade
    FROM Student_in_Event
    WHERE Grade IS NOT NULL
    GROUP BY Student
)
SELECT CAST(AVG(AverageGrade) AS decimal(4, 2)) AS "Average of student grade averages"
FROM GradesPerStudent;
-- Expected result with the demo data (1 row)
-- Average of student grade averages
-- 2.69

-- Count enrollments per lecture first, then average those counts by semester.
-- Exercise 07. Count enrollments for each lecture, including lectures with zero enrollments, then
-- average those counts by semester.
-- Return: Semester, Enrollments per lecture.
WITH RECURSIVE EnrollmentsPerLecture AS (
    SELECT e.Name, e.Semester, COUNT(b.id) AS TotalCount
    FROM Events AS e
    LEFT JOIN Student_in_Event AS b ON b.Event = e.Name AND b.Semester = e.Semester
    GROUP BY e.Name, e.Semester
)
SELECT Semester, CAST(AVG(CAST(TotalCount AS decimal(12, 2))) AS decimal(12, 2)) AS "Enrollments per lecture"
FROM EnrollmentsPerLecture
GROUP BY Semester
ORDER BY Semester;
-- Expected result with the demo data (4 rows)
-- Semester | Enrollments per lecture
-- ss26 | 5.80
-- ss27 | 5.40
-- ws25 | 6.60
-- ws26 | 7.40

-- LEFT JOIN: include students with no enrollments.
-- Use b.id to distinguish a missing enrollment from an enrollment without a grade.
-- Exercise 08. List every student and any enrollments. Distinguish 'Not enrolled', 'Grade
-- pending', and 'Grade recorded' in a status column.
-- Return: Student, Lecture, Semester, Grade, Status.
SELECT s.Name AS Student, b.Event AS Lecture, b.Semester, b.Grade AS Grade,
       CASE WHEN b.id IS NULL THEN 'Not enrolled'
            WHEN b.Grade IS NULL THEN 'Grade pending'
            ELSE 'Grade recorded'
       END AS Status
FROM Students AS s
LEFT JOIN Student_in_Event AS b ON b.Student = s.Matriculation
ORDER BY s.Name, b.Semester, b.Event;
-- Expected result with the demo data (134 rows)
-- Student | Lecture | Semester | Grade | Status
-- Adam Jung | NULL | NULL | NULL | Not enrolled
-- Alina Kuhn | Applied Cryptography | ss26 | NULL | Grade pending
-- Alina Kuhn | Statistics | ws25 | 2.7 | Grade recorded
-- Alina Kuhn | Software Engineering | ws26 | 4.0 | Grade recorded
-- Anna Becker | Applied Cryptography | ss26 | NULL | Grade pending
-- Anton Schmitt | Statistics | ws25 | 2.3 | Grade recorded
-- Ayla Arnold | IT Security | ss27 | 2.0 | Grade recorded
-- Ayla Arnold | Mathematics I | ws26 | NULL | Grade pending
-- Ben Krueger | Machine Learning | ss26 | NULL | Grade pending
-- Ben Krueger | Operating Systems | ws25 | 1.7 | Grade recorded
-- Ben Krueger | Mathematics I | ws26 | 3.0 | Grade recorded
-- Clara Koch | NULL | NULL | NULL | Not enrolled
-- David Simon | Computer Networks | ss26 | NULL | Grade pending
-- David Simon | Human-Computer Interaction | ws25 | 3.7 | Grade recorded
-- David Simon | Computer Graphics | ws26 | 1.3 | Grade recorded
-- Elias Klein | Web Development | ss27 | 5.0 | Grade recorded
-- Elias Klein | Computer Graphics | ws26 | 3.3 | Grade recorded
-- Elisa Peter | Distributed Systems | ws25 | NULL | Grade pending
-- Ella Fischer | Machine Learning | ss26 | NULL | Grade pending
-- Ella Fischer | IT Security | ss27 | NULL | Grade pending
-- Ella Fischer | Operating Systems | ws25 | 1.7 | Grade recorded
-- Ella Fischer | Mathematics I | ws26 | 3.0 | Grade recorded
-- Emil Richter | IT Security | ss27 | 2.7 | Grade recorded
-- Emma Braun | Programming I | ss26 | 1.7 | Grade recorded
-- Emma Braun | Web Development | ss27 | NULL | Grade pending
-- Emma Braun | Distributed Systems | ws25 | 5.0 | Grade recorded
-- Emma Braun | Computer Graphics | ws26 | 3.0 | Grade recorded
-- Emma Braun | Programming II | ws26 | 2.0 | Grade recorded
-- Erik Lorenz | IT Security | ss27 | NULL | Grade pending
-- Erik Lorenz | Databases I | ws25 | 4.0 | Grade recorded
-- Eva Berger | Machine Learning | ss26 | 3.3 | Grade recorded
-- Eva Berger | IT Security | ss27 | 1.0 | Grade recorded
-- Eva Berger | Databases I | ws25 | 2.0 | Grade recorded
-- Eva Berger | Mathematics I | ws26 | 5.0 | Grade recorded
-- Felix Braun | Computer Networks | ss26 | 3.7 | Grade recorded
-- Felix Braun | Linear Algebra | ss27 | 2.3 | Grade recorded
-- Felix Braun | Human-Computer Interaction | ws25 | 2.7 | Grade recorded
-- Felix Braun | Computer Graphics | ws26 | 4.0 | Grade recorded
-- Finn Bauer | Machine Learning | ss26 | 3.7 | Grade recorded
-- Finn Bauer | Project Management | ss27 | 2.3 | Grade recorded
-- Finn Bauer | Operating Systems | ws25 | 3.3 | Grade recorded
-- Finn Bauer | Mathematics I | ws26 | 1.0 | Grade recorded
-- Finn Bauer | Software Engineering | ws26 | 2.0 | Grade recorded
-- Frieda Vogel | Programming I | ss26 | NULL | Grade pending
-- Frieda Vogel | Data Visualization | ss27 | NULL | Grade pending
-- Frieda Vogel | Statistics | ws25 | 3.0 | Grade recorded
-- Frieda Vogel | Programming II | ws26 | 1.7 | Grade recorded
-- Greta Walter | Computer Networks | ss26 | 2.0 | Grade recorded
-- Greta Walter | Computer Graphics | ws26 | NULL | Grade pending
-- Hanna Lang | Applied Cryptography | ss26 | NULL | Grade pending
-- Hanna Lang | Statistics | ws25 | 2.3 | Grade recorded
-- Henry Werner | Computer Networks | ss26 | 2.7 | Grade recorded
-- Henry Werner | Linear Algebra | ss27 | 1.3 | Grade recorded
-- Henry Werner | Human-Computer Interaction | ws25 | 1.7 | Grade recorded
-- Henry Werner | Cloud Computing | ws26 | 4.0 | Grade recorded
-- Henry Werner | Computer Graphics | ws26 | 3.0 | Grade recorded
-- Ida Keller | Machine Learning | ss26 | 3.0 | Grade recorded
-- Ida Keller | IT Security | ss27 | 5.0 | Grade recorded
-- Ida Keller | Mathematics I | ws26 | 4.0 | Grade recorded
-- Jakob Beck | Programming I | ss26 | 4.0 | Grade recorded
-- Jakob Beck | Data Visualization | ss27 | NULL | Grade pending
-- Jakob Beck | Distributed Systems | ws25 | 3.0 | Grade recorded
-- Jakob Beck | Programming II | ws26 | 5.0 | Grade recorded
-- Jona Brandt | NULL | NULL | NULL | Not enrolled
-- Jonas Weiss | IT Security | ss27 | 2.0 | Grade recorded
-- Jonas Weiss | Databases I | ws25 | 3.0 | Grade recorded
-- Jonas Weiss | Mathematics I | ws26 | NULL | Grade pending
-- Julian Schuster | Machine Learning | ss26 | 1.3 | Grade recorded
-- Julian Schuster | IT Security | ss27 | 2.7 | Grade recorded
-- Julian Schuster | Project Management | ss27 | 3.7 | Grade recorded
-- Julian Schuster | Operating Systems | ws25 | 1.0 | Grade recorded
-- Julian Schuster | Mathematics I | ws26 | NULL | Grade pending
-- Lea Braun | Mathematics I | ws26 | 1.3 | Grade recorded
-- Leni Dietrich | NULL | NULL | NULL | Not enrolled
-- Leon Wolf | IT Security | ss27 | 1.7 | Grade recorded
-- Leon Wolf | Mathematics I | ws26 | 1.3 | Grade recorded
-- Liam Maier | NULL | NULL | NULL | Not enrolled
-- Lina Neumann | Databases II | ss26 | NULL | Grade pending
-- Lina Neumann | Linear Algebra | ss27 | NULL | Grade pending
-- Lina Neumann | Human-Computer Interaction | ws25 | 4.0 | Grade recorded
-- Lina Neumann | Cloud Computing | ws26 | 2.7 | Grade recorded
-- Luca Haas | Machine Learning | ss26 | 1.0 | Grade recorded
-- Luca Haas | Project Management | ss27 | 3.3 | Grade recorded
-- Luca Haas | Operating Systems | ws25 | NULL | Grade pending
-- Luca Haas | Mathematics I | ws26 | 2.0 | Grade recorded
-- Luis Wagner | Applied Cryptography | ss26 | NULL | Grade pending
-- Luis Wagner | Data Visualization | ss27 | NULL | Grade pending
-- Luis Wagner | Statistics | ws25 | NULL | Grade pending
-- Luis Wagner | Programming II | ws26 | NULL | Grade pending
-- Luisa Kraus | Computer Graphics | ws26 | 3.3 | Grade recorded
-- Marie Seidel | Databases II | ss26 | 1.7 | Grade recorded
-- Marie Seidel | Databases I | ws25 | 1.3 | Grade recorded
-- Mia Weber | Databases I | ws25 | NULL | Grade pending
-- Mila Scholz | Programming I | ss26 | 4.0 | Grade recorded
-- Mila Scholz | Data Visualization | ss27 | NULL | Grade pending
-- Mila Scholz | Distributed Systems | ws25 | 3.0 | Grade recorded
-- Mila Scholz | Statistics | ws25 | 2.0 | Grade recorded
-- Mila Scholz | Programming II | ws26 | 5.0 | Grade recorded
-- Moritz Kaiser | Software Engineering | ws26 | 2.3 | Grade recorded
-- Nele Hartmann | Computer Networks | ss26 | NULL | Grade pending
-- Nele Hartmann | Human-Computer Interaction | ws25 | 3.7 | Grade recorded
-- Nele Hartmann | Computer Graphics | ws26 | 1.3 | Grade recorded
-- Noah Klein | NULL | NULL | NULL | Not enrolled
-- Nora Fuchs | NULL | NULL | NULL | Not enrolled
-- Oskar Lange | Web Development | ss27 | 1.7 | Grade recorded
-- Paul Schwarz | Computer Networks | ss26 | 5.0 | Grade recorded
-- Paul Schwarz | Human-Computer Interaction | ws25 | 3.3 | Grade recorded
-- Paula Winter | Machine Learning | ss26 | 2.3 | Grade recorded
-- Paula Winter | IT Security | ss27 | 3.7 | Grade recorded
-- Paula Winter | Databases I | ws25 | 1.0 | Grade recorded
-- Paula Winter | Operating Systems | ws25 | 2.0 | Grade recorded
-- Paula Winter | Mathematics I | ws26 | 3.3 | Grade recorded
-- Sara Scholz | Applied Cryptography | ss26 | NULL | Grade pending
-- Sara Scholz | Software Engineering | ws26 | NULL | Grade pending
-- Simon Graf | NULL | NULL | NULL | Not enrolled
-- Sofia Hofmann | Machine Learning | ss26 | 3.7 | Grade recorded
-- Sofia Hofmann | Project Management | ss27 | 2.3 | Grade recorded
-- Sofia Hofmann | Operating Systems | ws25 | 3.3 | Grade recorded
-- Sofia Hofmann | Mathematics I | ws26 | 1.0 | Grade recorded
-- Sofia Hofmann | Software Engineering | ws26 | 2.0 | Grade recorded
-- Theo Frank | Databases II | ss26 | 1.3 | Grade recorded
-- Theo Frank | Linear Algebra | ss27 | 2.7 | Grade recorded
-- Theo Frank | Databases I | ws25 | NULL | Grade pending
-- Theo Frank | Human-Computer Interaction | ws25 | 3.0 | Grade recorded
-- Theo Frank | Cloud Computing | ws26 | 1.7 | Grade recorded
-- Tom Roth | Applied Cryptography | ss26 | NULL | Grade pending
-- Tom Roth | Data Visualization | ss27 | NULL | Grade pending
-- Tom Roth | Statistics | ws25 | 5.0 | Grade recorded
-- Tom Roth | Programming II | ws26 | 3.0 | Grade recorded
-- Tom Roth | Software Engineering | ws26 | NULL | Grade pending
-- Zoe Reuter | Computer Networks | ss26 | 2.7 | Grade recorded
-- Zoe Reuter | Linear Algebra | ss27 | 1.3 | Grade recorded
-- Zoe Reuter | Human-Computer Interaction | ws25 | 1.7 | Grade recorded
-- Zoe Reuter | Cloud Computing | ws26 | 4.0 | Grade recorded

-- Lecturers who teach no lectures get a count of 0.
-- Exercise 09. List every lecturer and their lecture count. Include lecturers with zero lectures.
-- Return: Lecturer, Lectures.
SELECT l.Name AS Lecturer, COUNT(e.Name) AS Lectures
FROM Lecturers AS l
LEFT JOIN Events AS e ON e.Lecturer = l.Name
GROUP BY l.Name
ORDER BY Lectures, l.Name;
-- Expected result with the demo data (15 rows)
-- Lecturer | Lectures
-- Eva Ott | 0
-- Meike Mohr | 0
-- Rami Nader | 0
-- Hannah Frey | 1
-- Jan Gross | 1
-- Klara Kern | 1
-- Lara Hahn | 1
-- Peter Jost | 1
-- Sven Lenz | 1
-- Leyla Can | 2
-- Mara Dietz | 2
-- Nina Adler | 2
-- Samira Ilhan | 2
-- Tobias Baum | 3
-- Viktor Engel | 3

-- List all lectures with the number of recorded grades.
-- Filtering grades in ON keeps lectures that have no recorded grade.
-- Exercise 10. List every lecture and semester with the number of recorded grades. Include
-- lectures that have no recorded grade.
-- Return: Lecture, Semester, Recorded grades.
SELECT e.Name AS Lecture, e.Semester, COUNT(b.id) AS "Recorded grades"
FROM Events AS e
LEFT JOIN Student_in_Event AS b ON b.Event = e.Name
                              AND b.Semester = e.Semester
                              AND b.Grade IS NOT NULL
GROUP BY e.Name, e.Semester
ORDER BY "Recorded grades", e.Name, e.Semester;
-- Expected result with the demo data (20 rows)
-- Lecture | Semester | Recorded grades
-- Applied Cryptography | ss26 | 0
-- Data Visualization | ss27 | 0
-- Databases II | ss26 | 2
-- Web Development | ss27 | 2
-- Distributed Systems | ws25 | 3
-- Programming I | ss26 | 3
-- Cloud Computing | ws26 | 4
-- Linear Algebra | ss27 | 4
-- Project Management | ss27 | 4
-- Software Engineering | ws26 | 4
-- Computer Networks | ss26 | 5
-- Databases I | ws25 | 5
-- Programming II | ws26 | 5
-- Operating Systems | ws25 | 6
-- Statistics | ws25 | 6
-- Computer Graphics | ws26 | 7
-- Machine Learning | ss26 | 7
-- Human-Computer Interaction | ws25 | 8
-- IT Security | ss27 | 8
-- Mathematics I | ws26 | 10

