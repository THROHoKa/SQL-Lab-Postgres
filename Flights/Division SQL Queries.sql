-- Flights | Division SQL Queries
-- Run Flights.sql first. All departure and arrival times are UTC.
-- Expected output lists every row. Prices are in EUR.

-- Connect to the Flights database before running this file.

-- Exercise 01. Show seats still available on flights 1 through 4. A booking takes up a
-- seat only on its own flight. Return flight number, seat ID and price in EUR,
-- ordered by flight and seat.
WITH RECURSIVE AvailableSeats AS (
    SELECT s.flight, s.id, s.price
    FROM seats AS s
    WHERE NOT EXISTS (
        SELECT 1
        FROM bookings AS b
        WHERE b.flight = s.flight AND b.seat = s.id
    )
)
SELECT flight AS Flight, id AS Seat, price AS "Price EUR"
FROM AvailableSeats
WHERE flight BETWEEN 1 AND 4
ORDER BY flight, id;
-- Expected result with the demo data (28 rows)
-- Flight | Seat | Price EUR
-- 1 | 11 | 290.00
-- 1 | 12 | 300.00
-- 1 | 21 | 155.00
-- 1 | 22 | 165.00
-- 1 | 23 | 150.00
-- 1 | 24 | 140.00
-- 1 | 92 | 75.00
-- 2 | 11 | 302.50
-- 2 | 12 | 312.50
-- 2 | 21 | 167.50
-- 2 | 22 | 177.50
-- 2 | 23 | 162.50
-- 2 | 24 | 152.50
-- 2 | 82 | 107.50
-- 2 | 92 | 87.50
-- 3 | 11 | 315.00
-- 3 | 12 | 325.00
-- 3 | 21 | 180.00
-- 3 | 22 | 190.00
-- 3 | 23 | 175.00
-- 3 | 24 | 165.00
-- 3 | 92 | 100.00
-- 4 | 11 | 530.00
-- 4 | 12 | 540.00
-- 4 | 23 | 390.00
-- 4 | 24 | 380.00
-- 4 | 82 | 335.00
-- 4 | 92 | 315.00

-- Exercise 02. Use two EXCEPT operations to find available seats on flights 1 through 13
-- that have every property in requested_booking_properties. Check each seat
-- on its own flight and allow additional properties. Return flight, seat and
-- price in EUR, ordered by flight and seat.
WITH RECURSIVE AvailableSeats AS (
    SELECT s.flight, s.id, s.price
    FROM seats AS s
    WHERE NOT EXISTS (
        SELECT 1
        FROM bookings AS b
        WHERE b.flight = s.flight AND b.seat = s.id
    )
),
RequiredProperties AS (
    SELECT property FROM requested_booking_properties
),
MissingProperties AS (
    SELECT s.flight, s.id, r.property
    FROM AvailableSeats AS s
    CROSS JOIN RequiredProperties AS r

    EXCEPT

    SELECT p.flight, p.seat, p.property
    FROM bookingProperty AS p
),
MatchingSeats AS (
    SELECT flight, id FROM AvailableSeats

    EXCEPT

    SELECT flight, id FROM MissingProperties
)
SELECT s.flight AS Flight, s.id AS Seat, s.price AS "Price EUR"
FROM AvailableSeats AS s
INNER JOIN MatchingSeats AS m ON m.flight = s.flight AND m.id = s.id
WHERE s.flight BETWEEN 1 AND 13
ORDER BY s.flight, s.id;
-- Expected result with the demo data (11 rows)
-- Flight | Seat | Price EUR
-- 1 | 21 | 155.00
-- 2 | 21 | 167.50
-- 3 | 21 | 180.00
-- 5 | 21 | 380.00
-- 6 | 21 | 160.00
-- 8 | 21 | 365.00
-- 9 | 21 | 507.50
-- 10 | 21 | 372.50
-- 11 | 21 | 365.00
-- 12 | 21 | 205.00
-- 13 | 21 | 350.00
