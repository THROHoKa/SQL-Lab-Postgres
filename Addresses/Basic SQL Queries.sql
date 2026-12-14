-- Worked solutions. Run Addresses.sql and select the Addresses database.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Addresses database before running this file.

-- Addresses | Basic SQL Queries
-- Run Addresses.sql first.

-- Single-table queries

-- Exercise 01. List each state with its name in uppercase and show its form of government.
-- Return: State, Government.
SELECT UPPER(StateName) AS State, Government
FROM State
ORDER BY StateName;
-- Expected result with the demo data (5 rows)
-- State | Government
-- EASTMARCH | Federal Republic
-- ISLE OF FERN | Elected Council
-- NORTHVALE | Parliamentary Republic
-- SOUTHRIDGE | Parliamentary Republic
-- WESTHAVEN | Constitutional Monarchy

-- Exercise 02. Show each place as 'Place, State' and convert its population to thousands, using
-- two decimal places.
-- Return: Place and state, Population in thousands.
SELECT CONCAT(PlaceName, ', ', StateName) AS "Place and state",
       CAST(Population / 1000.0 AS decimal(10, 2)) AS "Population in thousands"
FROM Place
ORDER BY Population DESC, StateName, PlaceName;
-- Expected result with the demo data (14 rows)
-- Place and state | Population in thousands
-- Springfield, Northvale | 126.40
-- Lakeview, Eastmarch | 89.00
-- Riverside, Westhaven | 75.70
-- Fairview, Southridge | 32.10
-- Bayport, Westhaven | 26.80
-- Springfield, Eastmarch | 21.45
-- Riverside, Northvale | 18.75
-- Springfield, Southridge | 2.38
-- Millbrook, Eastmarch | 1.84
-- Hillview, Westhaven | 1.12
-- Ash Hollow, Northvale | 0.64
-- Hillview, Eastmarch | 0.24
-- Pine Crossing, Northvale | 0.09
-- Red Hollow, Southridge | 0.07

-- Exercise 03. Show each street's length in metres and kilometres, with three decimal places for
-- kilometres. Sort longest streets first.
-- Return: Street, Metres, Kilometres.
SELECT StreetName AS Street, Length AS Metres,
       CAST(Length / 1000.0 AS decimal(10, 3)) AS Kilometres
FROM Street
ORDER BY Length DESC, StateName, PlaceName, StreetName;
-- Expected result with the demo data (34 rows)
-- Street | Metres | Kilometres
-- Lake Avenue | 2640.00 | 2.640
-- River Road | 2400.00 | 2.400
-- Maple Avenue | 2080.00 | 2.080
-- Main Street | 1880.00 | 1.880
-- Harbour Road | 1750.00 | 1.750
-- Station Road | 1710.00 | 1.710
-- Main Street | 1710.00 | 1.710
-- Station Road | 1470.00 | 1.470
-- Station Road | 1345.00 | 1.345
-- Main Street | 1250.00 | 1.250
-- Station Road | 1245.00 | 1.245
-- Quay Road | 1140.00 | 1.140
-- Park Avenue | 1100.00 | 1.100
-- Main Street | 990.00 | 0.990
-- Market Street | 970.00 | 0.970
-- Main Street | 920.00 | 0.920
-- Station Road | 820.00 | 0.820
-- Market Street | 820.00 | 0.820
-- Main Street | 760.00 | 0.760
-- Market Street | 680.50 | 0.681
-- Mill Road | 580.00 | 0.580
-- Market Street | 510.00 | 0.510
-- Bridge Lane | 450.25 | 0.450
-- Market Street | 440.00 | 0.440
-- Main Street | 415.00 | 0.415
-- Orchard Lane | 410.00 | 0.410
-- Main Street | 370.00 | 0.370
-- Bridge Lane | 335.50 | 0.336
-- Main Street | 320.00 | 0.320
-- Gull Lane | 260.00 | 0.260
-- Hill Lane | 210.00 | 0.210
-- Hill Lane | 190.00 | 0.190
-- Church Lane | 185.00 | 0.185
-- Orchard Lane | 152.50 | 0.153

-- Exercise 04. List each place with its type and classify it by whether its population is at least
-- 50,000.
-- Return: Place, Place type, Population band.
SELECT PlaceName AS Place, Type AS "Place type",
       CASE WHEN Population >= 50000 THEN '50,000 or more' ELSE 'Under 50,000' END AS "Population band"
FROM Place
ORDER BY StateName, PlaceName;
-- Expected result with the demo data (14 rows)
-- Place | Place type | Population band
-- Hillview | Hamlet | Under 50,000
-- Lakeview | City | 50,000 or more
-- Millbrook | Village | Under 50,000
-- Springfield | Town | Under 50,000
-- Ash Hollow | Village | Under 50,000
-- Pine Crossing | Hamlet | Under 50,000
-- Riverside | Town | Under 50,000
-- Springfield | City | 50,000 or more
-- Fairview | Town | Under 50,000
-- Red Hollow | Hamlet | Under 50,000
-- Springfield | Village | Under 50,000
-- Bayport | Town | Under 50,000
-- Hillview | Village | Under 50,000
-- Riverside | City | 50,000 or more

-- INNER JOIN with two tables

-- Exercise 05. Join places to states. Show the place name, state, place type, and government.
-- Return: Place, State, Place type, Government.
SELECT p.PlaceName AS Place, s.StateName AS State,
       p.Type AS "Place type", s.Government
FROM Place AS p
INNER JOIN State AS s ON s.StateName = p.StateName
ORDER BY s.StateName, p.PlaceName;
-- Expected result with the demo data (14 rows)
-- Place | State | Place type | Government
-- Hillview | Eastmarch | Hamlet | Federal Republic
-- Lakeview | Eastmarch | City | Federal Republic
-- Millbrook | Eastmarch | Village | Federal Republic
-- Springfield | Eastmarch | Town | Federal Republic
-- Ash Hollow | Northvale | Village | Parliamentary Republic
-- Pine Crossing | Northvale | Hamlet | Parliamentary Republic
-- Riverside | Northvale | Town | Parliamentary Republic
-- Springfield | Northvale | City | Parliamentary Republic
-- Fairview | Southridge | Town | Parliamentary Republic
-- Red Hollow | Southridge | Hamlet | Parliamentary Republic
-- Springfield | Southridge | Village | Parliamentary Republic
-- Bayport | Westhaven | Town | Constitutional Monarchy
-- Hillview | Westhaven | Village | Constitutional Monarchy
-- Riverside | Westhaven | City | Constitutional Monarchy

-- Both columns of the place key are needed.
-- Exercise 06. Find streets named Main Street and join them to their places using both the state
-- name and place name.
-- Return: Street, Place, State, Street type.
SELECT r.StreetName AS Street, p.PlaceName AS Place,
       p.StateName AS State, r.Type AS "Street type"
FROM Street AS r
INNER JOIN Place AS p ON p.StateName = r.StateName AND p.PlaceName = r.PlaceName
WHERE r.StreetName = 'Main Street'
ORDER BY p.StateName, p.PlaceName;
-- Expected result with the demo data (9 rows)
-- Street | Place | State | Street type
-- Main Street | Lakeview | Eastmarch | Street
-- Main Street | Millbrook | Eastmarch | Street
-- Main Street | Springfield | Eastmarch | Street
-- Main Street | Ash Hollow | Northvale | Street
-- Main Street | Riverside | Northvale | Street
-- Main Street | Springfield | Northvale | Street
-- Main Street | Fairview | Southridge | Street
-- Main Street | Springfield | Southridge | Street
-- Main Street | Riverside | Westhaven | Street

-- INNER JOIN with three tables

-- Exercise 07. Join streets, places, and states. Show the street, place, state, government, and
-- street length.
-- Return: Street, Place, State, Government, Metres.
SELECT r.StreetName AS Street, p.PlaceName AS Place,
       s.StateName AS State, s.Government, r.Length AS Metres
FROM Street AS r
INNER JOIN Place AS p ON p.StateName = r.StateName AND p.PlaceName = r.PlaceName
INNER JOIN State AS s ON s.StateName = p.StateName
ORDER BY s.StateName, p.PlaceName, r.StreetName;
-- Expected result with the demo data (34 rows)
-- Street | Place | State | Government | Metres
-- Lake Avenue | Lakeview | Eastmarch | Federal Republic | 2640.00
-- Main Street | Lakeview | Eastmarch | Federal Republic | 1880.00
-- Market Street | Lakeview | Eastmarch | Federal Republic | 970.00
-- Station Road | Lakeview | Eastmarch | Federal Republic | 1245.00
-- Main Street | Millbrook | Eastmarch | Federal Republic | 370.00
-- Mill Road | Millbrook | Eastmarch | Federal Republic | 580.00
-- Church Lane | Springfield | Eastmarch | Federal Republic | 185.00
-- Main Street | Springfield | Eastmarch | Federal Republic | 760.00
-- Market Street | Springfield | Eastmarch | Federal Republic | 440.00
-- Hill Lane | Ash Hollow | Northvale | Parliamentary Republic | 210.00
-- Main Street | Ash Hollow | Northvale | Parliamentary Republic | 320.00
-- Bridge Lane | Riverside | Northvale | Parliamentary Republic | 335.50
-- Main Street | Riverside | Northvale | Parliamentary Republic | 920.00
-- River Road | Riverside | Northvale | Parliamentary Republic | 2400.00
-- Main Street | Springfield | Northvale | Parliamentary Republic | 1250.00
-- Maple Avenue | Springfield | Northvale | Parliamentary Republic | 2080.00
-- Market Street | Springfield | Northvale | Parliamentary Republic | 680.50
-- Orchard Lane | Springfield | Northvale | Parliamentary Republic | 410.00
-- Station Road | Springfield | Northvale | Parliamentary Republic | 1710.00
-- Main Street | Fairview | Southridge | Parliamentary Republic | 990.00
-- Park Avenue | Fairview | Southridge | Parliamentary Republic | 1100.00
-- Station Road | Fairview | Southridge | Parliamentary Republic | 1345.00
-- Main Street | Springfield | Southridge | Parliamentary Republic | 415.00
-- Orchard Lane | Springfield | Southridge | Parliamentary Republic | 152.50
-- Station Road | Springfield | Southridge | Parliamentary Republic | 820.00
-- Gull Lane | Bayport | Westhaven | Constitutional Monarchy | 260.00
-- Harbour Road | Bayport | Westhaven | Constitutional Monarchy | 1750.00
-- Market Street | Bayport | Westhaven | Constitutional Monarchy | 510.00
-- Hill Lane | Hillview | Westhaven | Constitutional Monarchy | 190.00
-- Bridge Lane | Riverside | Westhaven | Constitutional Monarchy | 450.25
-- Main Street | Riverside | Westhaven | Constitutional Monarchy | 1710.00
-- Market Street | Riverside | Westhaven | Constitutional Monarchy | 820.00
-- Quay Road | Riverside | Westhaven | Constitutional Monarchy | 1140.00
-- Station Road | Riverside | Westhaven | Constitutional Monarchy | 1470.00

-- Exercise 08. Show roads in places classified as towns. Use all three tables and show which state
-- and town each road belongs to.
-- Return: State, Town, Road, Metres.
SELECT s.StateName AS State, p.PlaceName AS Town, r.StreetName AS Road,
       r.Length AS Metres
FROM State AS s
INNER JOIN Place AS p ON p.StateName = s.StateName
INNER JOIN Street AS r ON r.StateName = p.StateName AND r.PlaceName = p.PlaceName
WHERE p.Type = 'Town' AND r.Type = 'Road'
ORDER BY s.StateName, p.PlaceName, r.Length DESC;
-- Expected result with the demo data (3 rows)
-- State | Town | Road | Metres
-- Northvale | Riverside | River Road | 2400.00
-- Southridge | Fairview | Station Road | 1345.00
-- Westhaven | Bayport | Harbour Road | 1750.00

-- Self-join: places with the same name in different states.
-- Exercise 09. Self-join places to find pairs with the same place name in different states. Show
-- each pair once, with both populations.
-- Return: Shared place name, State A, State B, Population A, Population B.
SELECT a.PlaceName AS "Shared place name", a.StateName AS "State A", b.StateName AS "State B",
       a.Population AS "Population A", b.Population AS "Population B"
FROM Place AS a
INNER JOIN Place AS b ON b.PlaceName = a.PlaceName AND a.StateName < b.StateName
ORDER BY a.PlaceName, a.StateName, b.StateName;
-- Expected result with the demo data (5 rows)
-- Shared place name | State A | State B | Population A | Population B
-- Hillview | Eastmarch | Westhaven | 240 | 1120
-- Riverside | Northvale | Westhaven | 18750 | 75700
-- Springfield | Eastmarch | Northvale | 21450 | 126400
-- Springfield | Eastmarch | Southridge | 21450 | 2380
-- Springfield | Northvale | Southridge | 126400 | 2380

