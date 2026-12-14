-- Addresses | Division SQL Queries | Worked solution
-- Run Addresses.sql and select the Addresses database.
-- Expected output lists every row.

-- Connect to the Addresses database before running this file.

-- Relational division: places with ALL three street names.
-- Carry both parts of the place key through each EXCEPT.
-- Exercise 01. Use two EXCEPT operations to find places with all three street names: Main Street,
-- Market Street, and Station Road. Carry both components of the place key through the division.
-- Return: State, Place.
WITH MissingStreets AS (
    SELECT p.StateName, p.PlaceName, required.StreetName
    FROM Place AS p
    CROSS JOIN (VALUES ('Main Street'), ('Market Street'), ('Station Road')) AS required(StreetName)

    EXCEPT

    SELECT StateName, PlaceName, StreetName FROM Street
)
SELECT StateName AS State, PlaceName AS Place FROM Place

EXCEPT

SELECT StateName, PlaceName FROM MissingStreets
ORDER BY State, Place;
-- Expected result with the demo data (3 rows)
-- State | Place
-- Eastmarch | Lakeview
-- Northvale | Springfield
-- Westhaven | Riverside

