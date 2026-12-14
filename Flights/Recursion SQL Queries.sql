-- Flights | Recursion SQL Queries
-- Run Flights.sql first. All departure and arrival times are UTC.
-- Expected output lists every row. Prices are in EUR.

-- Connect to the Flights database before running this file.

-- Exercise 01. Ignore departure times and list every simple city route starting in Munich.
-- Treat repeated flights between the same two cities as a single directed link.
-- Carry the visited cities along each path so no city repeats. Return the number
-- of legs, the final city and the route. Sort by leg count and route.
WITH RECURSIVE Legs AS (
    SELECT DISTINCT start, destination
    FROM flights
),
Routes AS (
    SELECT destination, 1 AS Legs,
           CAST(CONCAT(start, ' > ', destination) AS text) AS RouteText,
           CAST(CONCAT('|', start, '|', destination, '|') AS text) AS Visited
    FROM Legs
    WHERE start = 'Munich'

    UNION ALL

    SELECT f.destination, r.Legs + 1,
           CAST(CONCAT(r.RouteText, ' > ', f.destination) AS text),
           CAST(CONCAT(r.Visited, f.destination, '|') AS text)
    FROM Routes AS r
    INNER JOIN Legs AS f ON f.start = r.destination
    WHERE POSITION(CONCAT('|', f.destination, '|') IN r.Visited) = 0
)
SELECT Legs, destination AS Destination, RouteText AS Route
FROM Routes
ORDER BY Legs, RouteText;
-- Expected result with the demo data (99 rows)
-- Legs | Destination | Route
-- 1 | Amsterdam | Munich > Amsterdam
-- 1 | Berlin | Munich > Berlin
-- 1 | London | Munich > London
-- 1 | New York | Munich > New York
-- 2 | New York | Munich > Amsterdam > New York
-- 2 | Singapore | Munich > Amsterdam > Singapore
-- 2 | Toronto | Munich > Amsterdam > Toronto
-- 2 | Amsterdam | Munich > Berlin > Amsterdam
-- 2 | New York | Munich > Berlin > New York
-- 2 | Lisbon | Munich > London > Lisbon
-- 2 | New York | Munich > London > New York
-- 2 | Toronto | Munich > London > Toronto
-- 2 | Amsterdam | Munich > New York > Amsterdam
-- 2 | Sao Paulo | Munich > New York > Sao Paulo
-- 2 | Toronto | Munich > New York > Toronto
-- 3 | Sao Paulo | Munich > Amsterdam > New York > Sao Paulo
-- 3 | Toronto | Munich > Amsterdam > New York > Toronto
-- 3 | Tokyo | Munich > Amsterdam > Singapore > Tokyo
-- 3 | London | Munich > Amsterdam > Toronto > London
-- 3 | New York | Munich > Amsterdam > Toronto > New York
-- 3 | New York | Munich > Berlin > Amsterdam > New York
-- 3 | Singapore | Munich > Berlin > Amsterdam > Singapore
-- 3 | Toronto | Munich > Berlin > Amsterdam > Toronto
-- 3 | Amsterdam | Munich > Berlin > New York > Amsterdam
-- 3 | Sao Paulo | Munich > Berlin > New York > Sao Paulo
-- 3 | Toronto | Munich > Berlin > New York > Toronto
-- 3 | New York | Munich > London > Lisbon > New York
-- 3 | Amsterdam | Munich > London > New York > Amsterdam
-- 3 | Sao Paulo | Munich > London > New York > Sao Paulo
-- 3 | Toronto | Munich > London > New York > Toronto
-- 3 | New York | Munich > London > Toronto > New York
-- 3 | Singapore | Munich > New York > Amsterdam > Singapore
-- 3 | Toronto | Munich > New York > Amsterdam > Toronto
-- 3 | Lisbon | Munich > New York > Sao Paulo > Lisbon
-- 3 | London | Munich > New York > Toronto > London
-- 4 | Lisbon | Munich > Amsterdam > New York > Sao Paulo > Lisbon
-- 4 | London | Munich > Amsterdam > New York > Toronto > London
-- 4 | Lisbon | Munich > Amsterdam > Toronto > London > Lisbon
-- 4 | New York | Munich > Amsterdam > Toronto > London > New York
-- 4 | Sao Paulo | Munich > Amsterdam > Toronto > New York > Sao Paulo
-- 4 | Sao Paulo | Munich > Berlin > Amsterdam > New York > Sao Paulo
-- 4 | Toronto | Munich > Berlin > Amsterdam > New York > Toronto
-- 4 | Tokyo | Munich > Berlin > Amsterdam > Singapore > Tokyo
-- 4 | London | Munich > Berlin > Amsterdam > Toronto > London
-- 4 | New York | Munich > Berlin > Amsterdam > Toronto > New York
-- 4 | Singapore | Munich > Berlin > New York > Amsterdam > Singapore
-- 4 | Toronto | Munich > Berlin > New York > Amsterdam > Toronto
-- 4 | Lisbon | Munich > Berlin > New York > Sao Paulo > Lisbon
-- 4 | London | Munich > Berlin > New York > Toronto > London
-- 4 | Amsterdam | Munich > London > Lisbon > New York > Amsterdam
-- 4 | Sao Paulo | Munich > London > Lisbon > New York > Sao Paulo
-- 4 | Toronto | Munich > London > Lisbon > New York > Toronto
-- 4 | Singapore | Munich > London > New York > Amsterdam > Singapore
-- 4 | Toronto | Munich > London > New York > Amsterdam > Toronto
-- 4 | Lisbon | Munich > London > New York > Sao Paulo > Lisbon
-- 4 | Amsterdam | Munich > London > Toronto > New York > Amsterdam
-- 4 | Sao Paulo | Munich > London > Toronto > New York > Sao Paulo
-- 4 | Tokyo | Munich > New York > Amsterdam > Singapore > Tokyo
-- 4 | London | Munich > New York > Amsterdam > Toronto > London
-- 4 | London | Munich > New York > Sao Paulo > Lisbon > London
-- 4 | Lisbon | Munich > New York > Toronto > London > Lisbon
-- 5 | London | Munich > Amsterdam > New York > Sao Paulo > Lisbon > London
-- 5 | Lisbon | Munich > Amsterdam > New York > Toronto > London > Lisbon
-- 5 | New York | Munich > Amsterdam > Toronto > London > Lisbon > New York
-- 5 | Sao Paulo | Munich > Amsterdam > Toronto > London > New York > Sao Paulo
-- 5 | Lisbon | Munich > Amsterdam > Toronto > New York > Sao Paulo > Lisbon
-- 5 | Lisbon | Munich > Berlin > Amsterdam > New York > Sao Paulo > Lisbon
-- 5 | London | Munich > Berlin > Amsterdam > New York > Toronto > London
-- 5 | Lisbon | Munich > Berlin > Amsterdam > Toronto > London > Lisbon
-- 5 | New York | Munich > Berlin > Amsterdam > Toronto > London > New York
-- 5 | Sao Paulo | Munich > Berlin > Amsterdam > Toronto > New York > Sao Paulo
-- 5 | Tokyo | Munich > Berlin > New York > Amsterdam > Singapore > Tokyo
-- 5 | London | Munich > Berlin > New York > Amsterdam > Toronto > London
-- 5 | London | Munich > Berlin > New York > Sao Paulo > Lisbon > London
-- 5 | Lisbon | Munich > Berlin > New York > Toronto > London > Lisbon
-- 5 | Singapore | Munich > London > Lisbon > New York > Amsterdam > Singapore
-- 5 | Toronto | Munich > London > Lisbon > New York > Amsterdam > Toronto
-- 5 | Tokyo | Munich > London > New York > Amsterdam > Singapore > Tokyo
-- 5 | Singapore | Munich > London > Toronto > New York > Amsterdam > Singapore
-- 5 | Lisbon | Munich > London > Toronto > New York > Sao Paulo > Lisbon
-- 5 | Lisbon | Munich > New York > Amsterdam > Toronto > London > Lisbon
-- 5 | Toronto | Munich > New York > Sao Paulo > Lisbon > London > Toronto
-- 6 | Toronto | Munich > Amsterdam > New York > Sao Paulo > Lisbon > London > Toronto
-- 6 | Sao Paulo | Munich > Amsterdam > Toronto > London > Lisbon > New York > Sao Paulo
-- 6 | Lisbon | Munich > Amsterdam > Toronto > London > New York > Sao Paulo > Lisbon
-- 6 | London | Munich > Amsterdam > Toronto > New York > Sao Paulo > Lisbon > London
-- 6 | London | Munich > Berlin > Amsterdam > New York > Sao Paulo > Lisbon > London
-- 6 | Lisbon | Munich > Berlin > Amsterdam > New York > Toronto > London > Lisbon
-- 6 | New York | Munich > Berlin > Amsterdam > Toronto > London > Lisbon > New York
-- 6 | Sao Paulo | Munich > Berlin > Amsterdam > Toronto > London > New York > Sao Paulo
-- 6 | Lisbon | Munich > Berlin > Amsterdam > Toronto > New York > Sao Paulo > Lisbon
-- 6 | Lisbon | Munich > Berlin > New York > Amsterdam > Toronto > London > Lisbon
-- 6 | Toronto | Munich > Berlin > New York > Sao Paulo > Lisbon > London > Toronto
-- 6 | Tokyo | Munich > London > Lisbon > New York > Amsterdam > Singapore > Tokyo
-- 6 | Tokyo | Munich > London > Toronto > New York > Amsterdam > Singapore > Tokyo
-- 7 | Toronto | Munich > Berlin > Amsterdam > New York > Sao Paulo > Lisbon > London > Toronto
-- 7 | Sao Paulo | Munich > Berlin > Amsterdam > Toronto > London > Lisbon > New York > Sao Paulo
-- 7 | Lisbon | Munich > Berlin > Amsterdam > Toronto > London > New York > Sao Paulo > Lisbon
-- 7 | London | Munich > Berlin > Amsterdam > Toronto > New York > Sao Paulo > Lisbon > London

-- Exercise 02. Find the scheduled itineraries departing Munich on 10 April 2027 UTC.
-- Allow one to three flights with 45 to 360 minutes between flights, inclusive,
-- and no repeated city. Return flight numbers, route, departure, arrival,
-- minutes in the air and total elapsed minutes, including layovers.
-- Sort by departure, arrival and flight numbers.
WITH RECURSIVE Routes AS (
    SELECT f.destination, 1 AS Legs, f.departure_time AS Departure, f.arrival_time AS Arrival,
           (EXTRACT(EPOCH FROM (f.arrival_time - f.departure_time)) / 60)::integer AS FlyingMinutes,
           CAST(CONCAT(f.start, ' > ', f.destination) AS text) AS RouteText,
           CAST(f.no AS text) AS FlightNumbers,
           CAST(CONCAT('|', f.start, '|', f.destination, '|') AS text) AS Visited
    FROM flights AS f
    WHERE f.start = 'Munich'
      AND f.departure_time >= '2027-04-10T00:00:00'
      AND f.departure_time < '2027-04-11T00:00:00'

    UNION ALL

    SELECT f.destination, r.Legs + 1, r.Departure, f.arrival_time,
           r.FlyingMinutes + (EXTRACT(EPOCH FROM (f.arrival_time - f.departure_time)) / 60)::integer,
           CAST(CONCAT(r.RouteText, ' > ', f.destination) AS text),
           CAST(CONCAT(r.FlightNumbers, ' > ', f.no) AS text),
           CAST(CONCAT(r.Visited, f.destination, '|') AS text)
    FROM Routes AS r
    INNER JOIN flights AS f
        ON f.start = r.destination
       AND f.departure_time >= (r.Arrival + INTERVAL '45 minutes')
       AND f.departure_time <= (r.Arrival + INTERVAL '360 minutes')
    WHERE r.Legs < 3
      AND POSITION(CONCAT('|', f.destination, '|') IN r.Visited) = 0
)
SELECT FlightNumbers AS Flights, RouteText AS Route, Departure, Arrival,
       FlyingMinutes AS "Flying minutes",
       (EXTRACT(EPOCH FROM (Arrival - Departure)) / 60)::integer AS "Elapsed minutes"
FROM Routes
ORDER BY Departure, Arrival, FlightNumbers;
-- Expected result with the demo data (33 rows)
-- Flights | Route | Departure | Arrival | Flying minutes | Elapsed minutes
-- 1 | Munich > Berlin | 2027-04-10T06:00:00 | 2027-04-10T07:10:00 | 70 | 70
-- 1 > 6 | Munich > Berlin > Amsterdam | 2027-04-10T06:00:00 | 2027-04-10T09:30:00 | 150 | 210
-- 1 > 5 | Munich > Berlin > New York | 2027-04-10T06:00:00 | 2027-04-10T17:20:00 | 590 | 680
-- 1 > 6 > 7 | Munich > Berlin > Amsterdam > New York | 2027-04-10T06:00:00 | 2027-04-10T18:55:00 | 655 | 775
-- 1 > 6 > 8 | Munich > Berlin > Amsterdam > Toronto | 2027-04-10T06:00:00 | 2027-04-10T20:10:00 | 640 | 850
-- 1 > 5 > 14 | Munich > Berlin > New York > Toronto | 2027-04-10T06:00:00 | 2027-04-10T22:00:00 | 690 | 960
-- 1 > 6 > 9 | Munich > Berlin > Amsterdam > Singapore | 2027-04-10T06:00:00 | 2027-04-11T00:25:00 | 925 | 1105
-- 1 > 5 > 15 | Munich > Berlin > New York > Amsterdam | 2027-04-10T06:00:00 | 2027-04-11T05:45:00 | 1025 | 1425
-- 1 > 5 > 16 | Munich > Berlin > New York > Sao Paulo | 2027-04-10T06:00:00 | 2027-04-11T08:20:00 | 1165 | 1580
-- 2 | Munich > Amsterdam | 2027-04-10T06:20:00 | 2027-04-10T07:55:00 | 95 | 95
-- 2 > 7 | Munich > Amsterdam > New York | 2027-04-10T06:20:00 | 2027-04-10T18:55:00 | 600 | 755
-- 2 > 8 | Munich > Amsterdam > Toronto | 2027-04-10T06:20:00 | 2027-04-10T20:10:00 | 585 | 830
-- 2 > 7 > 14 | Munich > Amsterdam > New York > Toronto | 2027-04-10T06:20:00 | 2027-04-10T22:00:00 | 700 | 940
-- 2 > 8 > 17 | Munich > Amsterdam > Toronto > New York | 2027-04-10T06:20:00 | 2027-04-10T23:20:00 | 685 | 1020
-- 2 > 9 | Munich > Amsterdam > Singapore | 2027-04-10T06:20:00 | 2027-04-11T00:25:00 | 870 | 1085
-- 2 > 8 > 18 | Munich > Amsterdam > Toronto > London | 2027-04-10T06:20:00 | 2027-04-11T06:35:00 | 1010 | 1455
-- 2 > 7 > 16 | Munich > Amsterdam > New York > Sao Paulo | 2027-04-10T06:20:00 | 2027-04-11T08:20:00 | 1175 | 1560
-- 2 > 9 > 48 | Munich > Amsterdam > Singapore > Tokyo | 2027-04-10T06:20:00 | 2027-04-11T08:50:00 | 1280 | 1590
-- 3 | Munich > London | 2027-04-10T07:15:00 | 2027-04-10T09:15:00 | 120 | 120
-- 3 > 12 | Munich > London > Lisbon | 2027-04-10T07:15:00 | 2027-04-10T13:05:00 | 290 | 350
-- 3 > 10 | Munich > London > New York | 2027-04-10T07:15:00 | 2027-04-10T18:50:00 | 625 | 695
-- 3 > 11 | Munich > London > Toronto | 2027-04-10T07:15:00 | 2027-04-10T19:10:00 | 610 | 715
-- 3 > 10 > 14 | Munich > London > New York > Toronto | 2027-04-10T07:15:00 | 2027-04-10T22:00:00 | 725 | 885
-- 3 > 12 > 13 | Munich > London > Lisbon > New York | 2027-04-10T07:15:00 | 2027-04-10T22:05:00 | 750 | 890
-- 3 > 11 > 17 | Munich > London > Toronto > New York | 2027-04-10T07:15:00 | 2027-04-10T23:20:00 | 710 | 965
-- 3 > 10 > 15 | Munich > London > New York > Amsterdam | 2027-04-10T07:15:00 | 2027-04-11T05:45:00 | 1060 | 1350
-- 3 > 10 > 16 | Munich > London > New York > Sao Paulo | 2027-04-10T07:15:00 | 2027-04-11T08:20:00 | 1200 | 1505
-- 4 | Munich > New York | 2027-04-10T10:00:00 | 2027-04-10T19:10:00 | 550 | 550
-- 4 > 14 | Munich > New York > Toronto | 2027-04-10T10:00:00 | 2027-04-10T22:00:00 | 650 | 720
-- 4 > 15 | Munich > New York > Amsterdam | 2027-04-10T10:00:00 | 2027-04-11T05:45:00 | 985 | 1185
-- 4 > 14 > 18 | Munich > New York > Toronto > London | 2027-04-10T10:00:00 | 2027-04-11T06:35:00 | 1075 | 1235
-- 4 > 16 | Munich > New York > Sao Paulo | 2027-04-10T10:00:00 | 2027-04-11T08:20:00 | 1125 | 1340
-- 4 > 15 > 34 | Munich > New York > Amsterdam > Singapore | 2027-04-10T10:00:00 | 2027-04-12T00:25:00 | 1760 | 2305
