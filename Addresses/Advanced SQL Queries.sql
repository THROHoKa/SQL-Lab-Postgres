-- Worked solutions. Run Addresses.sql and select the Addresses database.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Addresses database before running this file.

-- Addresses | Advanced SQL Queries
-- Run Addresses.sql first.

-- Single-table aggregation

-- Exercise 01. Count the places of each type.
-- Return: Place type, Places.
SELECT Type AS "Place type", COUNT(PlaceName) AS Places
FROM Place
GROUP BY Type
ORDER BY Type;
-- Expected result with the demo data (4 rows)
-- Place type | Places
-- City | 3
-- Hamlet | 3
-- Town | 4
-- Village | 4

-- Exercise 02. Sum street lengths in metres for each street type.
-- Return: Street type, Total metres.
SELECT Type AS "Street type", SUM(Length) AS "Total metres"
FROM Street
GROUP BY Type
ORDER BY "Total metres" DESC, Type;
-- Expected result with the demo data (4 rows)
-- Street type | Total metres
-- Road | 12460.00
-- Street | 12035.50
-- Avenue | 5820.00
-- Lane | 2193.25

-- Exercise 03. Calculate the average place population per state and display two decimal places.
-- Return: State, Average place population.
SELECT StateName AS State, CAST(AVG(CAST(Population AS decimal(12, 2))) AS decimal(12, 2)) AS "Average place population"
FROM Place
GROUP BY StateName
ORDER BY StateName;
-- Expected result with the demo data (4 rows)
-- State | Average place population
-- Eastmarch | 28132.50
-- Northvale | 36468.75
-- Southridge | 11517.33
-- Westhaven | 34540.00

-- Aggregation after a join

-- Exercise 04. Join places to streets using the full place key. Show the street count and average
-- street length by place type.
-- Return: Place type, Streets, Average street length in metres.
SELECT p.Type AS "Place type", COUNT(r.StreetName) AS Streets,
       CAST(AVG(r.Length) AS decimal(12, 2)) AS "Average street length in metres"
FROM Place AS p
INNER JOIN Street AS r ON r.StateName = p.StateName AND r.PlaceName = p.PlaceName
GROUP BY p.Type
ORDER BY p.Type;
-- Expected result with the demo data (3 rows)
-- Place type | Streets | Average street length in metres
-- City | 14 | 1318.27
-- Town | 12 | 916.29
-- Village | 8 | 382.19

-- Exercise 05. Join all three tables and sum street length by state and street type.
-- Return: State, Street type, Total metres.
SELECT s.StateName AS State, r.Type AS "Street type",
       SUM(r.Length) AS "Total metres"
FROM State AS s
INNER JOIN Place AS p ON p.StateName = s.StateName
INNER JOIN Street AS r ON r.StateName = p.StateName AND r.PlaceName = p.PlaceName
GROUP BY s.StateName, r.Type
ORDER BY s.StateName, r.Type;
-- Expected result with the demo data (15 rows)
-- State | Street type | Total metres
-- Eastmarch | Avenue | 2640.00
-- Eastmarch | Lane | 185.00
-- Eastmarch | Road | 1825.00
-- Eastmarch | Street | 4420.00
-- Northvale | Avenue | 2080.00
-- Northvale | Lane | 955.50
-- Northvale | Road | 4110.00
-- Northvale | Street | 3170.50
-- Southridge | Avenue | 1100.00
-- Southridge | Lane | 152.50
-- Southridge | Road | 2165.00
-- Southridge | Street | 1405.00
-- Westhaven | Lane | 900.25
-- Westhaven | Road | 4360.00
-- Westhaven | Street | 3040.00

-- Nested aggregation: sum lengths per place, then average those totals.
-- This average covers places with at least one recorded street.
-- Exercise 06. Sum street lengths per place using both parts of the place key, then average those
-- totals. Include only places with recorded streets.
-- Return: Average street network length in metres.
WITH RECURSIVE LengthPerPlace AS (
    SELECT StateName, PlaceName, SUM(Length) AS TotalLength
    FROM Street
    GROUP BY StateName, PlaceName
)
SELECT CAST(AVG(TotalLength) AS decimal(12, 2)) AS "Average street network length in metres"
FROM LengthPerPlace;
-- Expected result with the demo data (1 row)
-- Average street network length in metres
-- 2955.34

-- Count places per state, including states with no recorded place, then average.
-- Exercise 07. Count places for every state, including states with zero places, then average the
-- state counts.
-- Return: Average places per state.
WITH RECURSIVE PlacesPerState AS (
    SELECT s.StateName, COUNT(p.PlaceName) AS PlaceCount
    FROM State AS s
    LEFT JOIN Place AS p ON p.StateName = s.StateName
    GROUP BY s.StateName
)
SELECT CAST(AVG(CAST(PlaceCount AS decimal(12, 2))) AS decimal(12, 2)) AS "Average places per state"
FROM PlacesPerState;
-- Expected result with the demo data (1 row)
-- Average places per state
-- 2.80

-- LEFT JOIN: keep places that have no recorded street.
-- Exercise 08. List every place with its street count and total street length. Use zeros for
-- places with no recorded streets.
-- Return: State, Place, Streets, Total metres.
SELECT p.StateName AS State, p.PlaceName AS Place,
       COUNT(r.StreetName) AS Streets, COALESCE(SUM(r.Length), 0) AS "Total metres"
FROM Place AS p
LEFT JOIN Street AS r ON r.StateName = p.StateName AND r.PlaceName = p.PlaceName
GROUP BY p.StateName, p.PlaceName
ORDER BY Streets, p.StateName, p.PlaceName;
-- Expected result with the demo data (14 rows)
-- State | Place | Streets | Total metres
-- Eastmarch | Hillview | 0 | 0.00
-- Northvale | Pine Crossing | 0 | 0.00
-- Southridge | Red Hollow | 0 | 0.00
-- Westhaven | Hillview | 1 | 190.00
-- Eastmarch | Millbrook | 2 | 950.00
-- Northvale | Ash Hollow | 2 | 530.00
-- Eastmarch | Springfield | 3 | 1385.00
-- Northvale | Riverside | 3 | 3655.50
-- Southridge | Fairview | 3 | 3435.00
-- Southridge | Springfield | 3 | 1387.50
-- Westhaven | Bayport | 3 | 2520.00
-- Eastmarch | Lakeview | 4 | 6735.00
-- Northvale | Springfield | 5 | 6130.50
-- Westhaven | Riverside | 5 | 5590.25

-- A filter in ON keeps places with no recorded street named Main Street.
-- Exercise 09. List every place and attach its Main Street and length if present. Keep places
-- without Main Street in the result.
-- Return: State, Place, Main Street, Metres.
SELECT p.StateName AS State, p.PlaceName AS Place,
       r.StreetName AS "Main Street", r.Length AS Metres
FROM Place AS p
LEFT JOIN Street AS r ON r.StateName = p.StateName
                         AND r.PlaceName = p.PlaceName
                         AND r.StreetName = 'Main Street'
ORDER BY p.StateName, p.PlaceName;
-- Expected result with the demo data (14 rows)
-- State | Place | Main Street | Metres
-- Eastmarch | Hillview | NULL | NULL
-- Eastmarch | Lakeview | Main Street | 1880.00
-- Eastmarch | Millbrook | Main Street | 370.00
-- Eastmarch | Springfield | Main Street | 760.00
-- Northvale | Ash Hollow | Main Street | 320.00
-- Northvale | Pine Crossing | NULL | NULL
-- Northvale | Riverside | Main Street | 920.00
-- Northvale | Springfield | Main Street | 1250.00
-- Southridge | Fairview | Main Street | 990.00
-- Southridge | Red Hollow | NULL | NULL
-- Southridge | Springfield | Main Street | 415.00
-- Westhaven | Bayport | NULL | NULL
-- Westhaven | Hillview | NULL | NULL
-- Westhaven | Riverside | Main Street | 1710.00

-- States with no recorded places.
-- Exercise 10. Use a LEFT JOIN to find states that have no recorded places.
-- Return: State, Government.
SELECT s.StateName AS State, s.Government
FROM State AS s
LEFT JOIN Place AS p ON p.StateName = s.StateName
WHERE p.PlaceName IS NULL
ORDER BY s.StateName;
-- Expected result with the demo data (1 row)
-- State | Government
-- Isle of Fern | Elected Council

