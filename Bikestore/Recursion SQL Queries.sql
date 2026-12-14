-- BikeStore | Recursion SQL Queries
-- Management exercises adapted from task.txt. The cycle detection exercise uses BikeStore staff only.
-- Run BikeStore.sql first. Expected results are based on the provided demo data.
-- NULL marks a missing value. Turnover is shown to two decimal places.

-- Connect to the BikeStore database before running this file.

-- Exercise 01. Find every manager-to-employee pair, including indirect reports. Start with direct
-- reports, then follow each report to their own reports. Jannette David should be paired with
-- Layla Terrell.
-- Return: Manager, Employee.
WITH RECURSIVE Management AS (
    -- Anchor: pair each manager with a direct report.
    SELECT manager_id AS ManagerID, staff_id AS EmployeeID
    FROM staffs
    WHERE manager_id IS NOT NULL

    UNION ALL

    -- Recursive step: follow the current employee to their direct reports.
    SELECT m.ManagerID, e.staff_id
    FROM Management AS m
    INNER JOIN staffs AS e ON e.manager_id = m.EmployeeID
)
SELECT CONCAT(g.first_name, ' ', g.last_name) AS Manager,
       CONCAT(e.first_name, ' ', e.last_name) AS Employee
FROM Management AS m
INNER JOIN staffs AS g ON g.staff_id = m.ManagerID
INNER JOIN staffs AS e ON e.staff_id = m.EmployeeID
ORDER BY Manager, Employee;
-- Expected result with the demo data (17 rows)
-- Manager | Employee
-- Fabiola Jackson | Bernardine Houston
-- Fabiola Jackson | Genna Serrano
-- Fabiola Jackson | Jannette David
-- Fabiola Jackson | Kali Vargas
-- Fabiola Jackson | Layla Terrell
-- Fabiola Jackson | Marcelene Boyer
-- Fabiola Jackson | Mireya Copeland
-- Fabiola Jackson | Venita Daniel
-- Fabiola Jackson | Virgie Wiggins
-- Jannette David | Bernardine Houston
-- Jannette David | Layla Terrell
-- Jannette David | Marcelene Boyer
-- Jannette David | Venita Daniel
-- Mireya Copeland | Genna Serrano
-- Mireya Copeland | Virgie Wiggins
-- Venita Daniel | Bernardine Houston
-- Venita Daniel | Layla Terrell

-- Exercise 02. Add a Relationship column. Label direct reports Direct and all other reports
-- Indirect.
-- Return: Manager, Employee, Relationship.
WITH RECURSIVE Management AS (
    -- Anchor: pair each manager with a direct report.
    SELECT manager_id AS ManagerID, staff_id AS EmployeeID, 1 AS Depth
    FROM staffs
    WHERE manager_id IS NOT NULL

    UNION ALL

    -- Recursive step: follow the current employee to their direct reports.
    SELECT m.ManagerID, e.staff_id, m.Depth + 1
    FROM Management AS m
    INNER JOIN staffs AS e ON e.manager_id = m.EmployeeID
)
SELECT CONCAT(g.first_name, ' ', g.last_name) AS Manager,
       CONCAT(e.first_name, ' ', e.last_name) AS Employee,
       CASE WHEN m.Depth = 1 THEN 'Direct' ELSE 'Indirect' END AS Relationship
FROM Management AS m
INNER JOIN staffs AS g ON g.staff_id = m.ManagerID
INNER JOIN staffs AS e ON e.staff_id = m.EmployeeID
ORDER BY Manager, Employee;
-- Expected result with the demo data (17 rows)
-- Manager | Employee | Relationship
-- Fabiola Jackson | Bernardine Houston | Indirect
-- Fabiola Jackson | Genna Serrano | Indirect
-- Fabiola Jackson | Jannette David | Direct
-- Fabiola Jackson | Kali Vargas | Direct
-- Fabiola Jackson | Layla Terrell | Indirect
-- Fabiola Jackson | Marcelene Boyer | Indirect
-- Fabiola Jackson | Mireya Copeland | Direct
-- Fabiola Jackson | Venita Daniel | Indirect
-- Fabiola Jackson | Virgie Wiggins | Indirect
-- Jannette David | Bernardine Houston | Indirect
-- Jannette David | Layla Terrell | Indirect
-- Jannette David | Marcelene Boyer | Direct
-- Jannette David | Venita Daniel | Direct
-- Mireya Copeland | Genna Serrano | Direct
-- Mireya Copeland | Virgie Wiggins | Direct
-- Venita Daniel | Bernardine Houston | Direct
-- Venita Daniel | Layla Terrell | Direct

-- Exercise 03. For indirect reports, show the next manager an assignment goes through. This is
-- the first person after the manager on the reporting path. Show NULL for a direct report.
-- Return: Manager, Employee, Relationship, Next manager.
WITH RECURSIVE Management AS (
    -- Anchor: pair each manager with a direct report.
    SELECT manager_id AS ManagerID, staff_id AS EmployeeID, 1 AS Depth, staff_id AS FirstHopID
    FROM staffs
    WHERE manager_id IS NOT NULL

    UNION ALL

    -- Recursive step: follow the current employee to their direct reports.
    SELECT m.ManagerID, e.staff_id, m.Depth + 1, m.FirstHopID
    FROM Management AS m
    INNER JOIN staffs AS e ON e.manager_id = m.EmployeeID
)
SELECT CONCAT(g.first_name, ' ', g.last_name) AS Manager,
       CONCAT(e.first_name, ' ', e.last_name) AS Employee,
       CASE WHEN m.Depth = 1 THEN 'Direct' ELSE 'Indirect' END AS Relationship,
       CASE WHEN h.staff_id IS NOT NULL THEN CONCAT(h.first_name, ' ', h.last_name) END AS "Next manager"
FROM Management AS m
INNER JOIN staffs AS g ON g.staff_id = m.ManagerID
INNER JOIN staffs AS e ON e.staff_id = m.EmployeeID
LEFT JOIN staffs AS h ON h.staff_id = m.FirstHopID AND m.Depth > 1
ORDER BY Manager, Employee;
-- Expected result with the demo data (17 rows)
-- Manager | Employee | Relationship | Next manager
-- Fabiola Jackson | Bernardine Houston | Indirect | Jannette David
-- Fabiola Jackson | Genna Serrano | Indirect | Mireya Copeland
-- Fabiola Jackson | Jannette David | Direct | NULL
-- Fabiola Jackson | Kali Vargas | Direct | NULL
-- Fabiola Jackson | Layla Terrell | Indirect | Jannette David
-- Fabiola Jackson | Marcelene Boyer | Indirect | Jannette David
-- Fabiola Jackson | Mireya Copeland | Direct | NULL
-- Fabiola Jackson | Venita Daniel | Indirect | Jannette David
-- Fabiola Jackson | Virgie Wiggins | Indirect | Mireya Copeland
-- Jannette David | Bernardine Houston | Indirect | Venita Daniel
-- Jannette David | Layla Terrell | Indirect | Venita Daniel
-- Jannette David | Marcelene Boyer | Direct | NULL
-- Jannette David | Venita Daniel | Direct | NULL
-- Mireya Copeland | Genna Serrano | Direct | NULL
-- Mireya Copeland | Virgie Wiggins | Direct | NULL
-- Venita Daniel | Bernardine Houston | Direct | NULL
-- Venita Daniel | Layla Terrell | Direct | NULL

-- Exercise 04. Add the number of intervening managers for each pair. A direct report has zero. An
-- assignment from Fabiola Jackson to Layla Terrell passes through two managers.
-- Return: Manager, Employee, Relationship, Next manager, Intervening managers.
WITH RECURSIVE Management AS (
    -- Anchor: pair each manager with a direct report.
    SELECT manager_id AS ManagerID, staff_id AS EmployeeID, 1 AS Depth, staff_id AS FirstHopID
    FROM staffs
    WHERE manager_id IS NOT NULL

    UNION ALL

    -- Recursive step: follow the current employee to their direct reports.
    SELECT m.ManagerID, e.staff_id, m.Depth + 1, m.FirstHopID
    FROM Management AS m
    INNER JOIN staffs AS e ON e.manager_id = m.EmployeeID
)
SELECT CONCAT(g.first_name, ' ', g.last_name) AS Manager,
       CONCAT(e.first_name, ' ', e.last_name) AS Employee,
       CASE WHEN m.Depth = 1 THEN 'Direct' ELSE 'Indirect' END AS Relationship,
       CASE WHEN h.staff_id IS NOT NULL THEN CONCAT(h.first_name, ' ', h.last_name) END AS "Next manager",
       m.Depth - 1 AS "Intervening managers"
FROM Management AS m
INNER JOIN staffs AS g ON g.staff_id = m.ManagerID
INNER JOIN staffs AS e ON e.staff_id = m.EmployeeID
LEFT JOIN staffs AS h ON h.staff_id = m.FirstHopID AND m.Depth > 1
ORDER BY Manager, Employee;
-- Expected result with the demo data (17 rows)
-- Manager | Employee | Relationship | Next manager | Intervening managers
-- Fabiola Jackson | Bernardine Houston | Indirect | Jannette David | 2
-- Fabiola Jackson | Genna Serrano | Indirect | Mireya Copeland | 1
-- Fabiola Jackson | Jannette David | Direct | NULL | 0
-- Fabiola Jackson | Kali Vargas | Direct | NULL | 0
-- Fabiola Jackson | Layla Terrell | Indirect | Jannette David | 2
-- Fabiola Jackson | Marcelene Boyer | Indirect | Jannette David | 1
-- Fabiola Jackson | Mireya Copeland | Direct | NULL | 0
-- Fabiola Jackson | Venita Daniel | Indirect | Jannette David | 1
-- Fabiola Jackson | Virgie Wiggins | Indirect | Mireya Copeland | 1
-- Jannette David | Bernardine Houston | Indirect | Venita Daniel | 1
-- Jannette David | Layla Terrell | Indirect | Venita Daniel | 1
-- Jannette David | Marcelene Boyer | Direct | NULL | 0
-- Jannette David | Venita Daniel | Direct | NULL | 0
-- Mireya Copeland | Genna Serrano | Direct | NULL | 0
-- Mireya Copeland | Virgie Wiggins | Direct | NULL | 0
-- Venita Daniel | Bernardine Houston | Direct | NULL | 0
-- Venita Daniel | Layla Terrell | Direct | NULL | 0

-- Exercise 05. Show everyone, their total number of direct and indirect reports, and average
-- monthly turnover. Count each report once. Keep staff with zero reports or zero turnover. Use
-- completed orders and line values after discount. Divide by the calendar months covered by the
-- order dates, including partial months. Which managers have zero turnover?
-- Return: Employee, Total reports, Average monthly turnover.
WITH RECURSIVE Management AS (
    -- Anchor: pair each manager with a direct report.
    SELECT manager_id AS ManagerID, staff_id AS EmployeeID
    FROM staffs
    WHERE manager_id IS NOT NULL

    UNION ALL

    -- Recursive step: follow the current employee to their direct reports.
    SELECT m.ManagerID, e.staff_id
    FROM Management AS m
    INNER JOIN staffs AS e ON e.manager_id = m.EmployeeID
),
ReportCounts AS (
    SELECT ManagerID, COUNT(DISTINCT EmployeeID) AS ReportCount
    FROM Management
    GROUP BY ManagerID
),
Sales AS (
    SELECT o.staff_id, SUM(i.quantity * i.list_price * (1 - i.discount)) AS Turnover
    FROM orders AS o
    INNER JOIN order_items AS i ON i.order_id = o.order_id
    WHERE o.order_status = 4
    GROUP BY o.staff_id
),
CalendarPeriod AS (
    SELECT (EXTRACT(YEAR FROM MAX(order_date)) - EXTRACT(YEAR FROM MIN(order_date))) * 12 + EXTRACT(MONTH FROM MAX(order_date)) - EXTRACT(MONTH FROM MIN(order_date)) + 1 AS MonthCount
    FROM orders
)
SELECT CONCAT(s.first_name, ' ', s.last_name) AS Employee,
       COALESCE(r.ReportCount, 0) AS "Total reports",
       CAST(COALESCE(t.Turnover, 0) / NULLIF(p.MonthCount, 0) AS decimal(12,2)) AS "Average monthly turnover"
FROM staffs AS s
LEFT JOIN ReportCounts AS r ON r.ManagerID = s.staff_id
LEFT JOIN Sales AS t ON t.staff_id = s.staff_id
CROSS JOIN CalendarPeriod AS p
ORDER BY "Total reports" DESC, Employee;
-- Expected result with the demo data (10 rows)
-- Employee | Total reports | Average monthly turnover
-- Fabiola Jackson | 9 | 0.00
-- Jannette David | 4 | 0.00
-- Mireya Copeland | 2 | 7101.86
-- Venita Daniel | 2 | 33157.69
-- Bernardine Houston | 0 | 0.00
-- Genna Serrano | 0 | 8252.66
-- Kali Vargas | 0 | 5098.05
-- Layla Terrell | 0 | 5805.78
-- Marcelene Boyer | 0 | 36423.45
-- Virgie Wiggins | 0 | 0.00

-- Exercise 06. Show the full reporting path from Fabiola Jackson to each employee under her. Show
-- the depth, using zero for Fabiola herself.
-- Return: Depth, Reporting path.
WITH RECURSIVE ReportingPaths AS (
    SELECT staff_id, 0 AS Depth,
           CAST(CONCAT(first_name, ' ', last_name) AS text) AS ReportingPath
    FROM staffs
    WHERE first_name = 'Fabiola' AND last_name = 'Jackson'

    UNION ALL

    SELECT e.staff_id, r.Depth + 1,
           CAST(CONCAT(r.ReportingPath, ' > ', e.first_name, ' ', e.last_name) AS text)
    FROM ReportingPaths AS r
    INNER JOIN staffs AS e ON e.manager_id = r.staff_id
)
SELECT Depth, ReportingPath AS "Reporting path"
FROM ReportingPaths
ORDER BY Depth, "Reporting path";
-- Expected result with the demo data (10 rows)
-- Depth | Reporting path
-- 0 | Fabiola Jackson
-- 1 | Fabiola Jackson > Jannette David
-- 1 | Fabiola Jackson > Kali Vargas
-- 1 | Fabiola Jackson > Mireya Copeland
-- 2 | Fabiola Jackson > Jannette David > Marcelene Boyer
-- 2 | Fabiola Jackson > Jannette David > Venita Daniel
-- 2 | Fabiola Jackson > Mireya Copeland > Genna Serrano
-- 2 | Fabiola Jackson > Mireya Copeland > Virgie Wiggins
-- 3 | Fabiola Jackson > Jannette David > Venita Daniel > Bernardine Houston
-- 3 | Fabiola Jackson > Jannette David > Venita Daniel > Layla Terrell

-- Exercise 07. Simulate a cycle without changing the tables. Add a hypothetical link from Layla
-- Terrell back to Fabiola Jackson. Start at Fabiola and detect a cycle by checking whether the
-- next staff ID is already in the current path. Include and flag the cycle-closing row, then stop
-- extending that branch.
-- Return: Depth, Reporting path, Cycle detected.
WITH RECURSIVE Links AS (
    SELECT manager_id AS ManagerID, staff_id AS EmployeeID
    FROM staffs
    WHERE manager_id IS NOT NULL

    UNION ALL

    SELECT layla.staff_id, fabiola.staff_id
    FROM staffs AS layla
    CROSS JOIN staffs AS fabiola
    WHERE layla.first_name = 'Layla' AND layla.last_name = 'Terrell'
      AND fabiola.first_name = 'Fabiola' AND fabiola.last_name = 'Jackson'
),
ReportingPaths AS (
    SELECT staff_id, 0 AS Depth,
           CAST(CONCAT(first_name, ' ', last_name) AS text) AS ReportingPath,
           CAST(CONCAT('|', staff_id, '|') AS text) AS Visited,
           0 AS IsCycle
    FROM staffs
    WHERE first_name = 'Fabiola' AND last_name = 'Jackson'

    UNION ALL

    SELECT e.staff_id, r.Depth + 1,
           CAST(CONCAT(r.ReportingPath, ' > ', e.first_name, ' ', e.last_name) AS text),
           CAST(CONCAT(r.Visited, e.staff_id, '|') AS text),
           CASE WHEN POSITION(CONCAT('|', e.staff_id, '|') IN r.Visited) > 0 THEN 1 ELSE 0 END
    FROM ReportingPaths AS r
    INNER JOIN Links AS l ON l.ManagerID = r.staff_id
    INNER JOIN staffs AS e ON e.staff_id = l.EmployeeID
    WHERE r.IsCycle = 0
)
SELECT Depth, ReportingPath AS "Reporting path", IsCycle AS "Cycle detected"
FROM ReportingPaths
ORDER BY Depth, "Reporting path";
-- Expected result with the demo data (11 rows)
-- Depth | Reporting path | Cycle detected
-- 0 | Fabiola Jackson | 0
-- 1 | Fabiola Jackson > Jannette David | 0
-- 1 | Fabiola Jackson > Kali Vargas | 0
-- 1 | Fabiola Jackson > Mireya Copeland | 0
-- 2 | Fabiola Jackson > Jannette David > Marcelene Boyer | 0
-- 2 | Fabiola Jackson > Jannette David > Venita Daniel | 0
-- 2 | Fabiola Jackson > Mireya Copeland > Genna Serrano | 0
-- 2 | Fabiola Jackson > Mireya Copeland > Virgie Wiggins | 0
-- 3 | Fabiola Jackson > Jannette David > Venita Daniel > Bernardine Houston | 0
-- 3 | Fabiola Jackson > Jannette David > Venita Daniel > Layla Terrell | 0
-- 4 | Fabiola Jackson > Jannette David > Venita Daniel > Layla Terrell > Fabiola Jackson | 1

