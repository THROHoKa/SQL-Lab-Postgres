-- Worked solutions. Select the Students demo database and run Students.sql.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Students database before running this file.

-- Students | Relational Division
-- Which students enrolled in ALL the lectures listed below?

-- Exercise 01. Use two EXCEPT operations to find students enrolled in both Databases I in ws25 and
-- IT Security in ss27. Match each requested lecture on both its name and semester.
-- Return: Student.
WITH RequiredLectures AS (
    SELECT v.Lecture, v.Semester
    FROM (VALUES ('Databases I', 'ws25'), ('IT Security', 'ss27')) AS v(Lecture, Semester)
),
MissingEnrollments AS (
    SELECT s.Matriculation, v.Lecture, v.Semester
    FROM Students AS s
    CROSS JOIN RequiredLectures AS v

    EXCEPT

    SELECT b.Student, b.Event, b.Semester
    FROM Student_in_Event AS b
),
MatchingStudents AS (
    SELECT Matriculation FROM Students

    EXCEPT

    SELECT Matriculation FROM MissingEnrollments
)
SELECT s.Name AS Student
FROM MatchingStudents AS p
INNER JOIN Students AS s ON s.Matriculation = p.Matriculation
ORDER BY s.Name;
-- Expected result with the demo data (4 rows)
-- Student
-- Erik Lorenz
-- Eva Berger
-- Jonas Weiss
-- Paula Winter

