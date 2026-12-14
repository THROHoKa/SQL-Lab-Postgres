-- Flights | Advanced SQL Queries
-- Run Flights.sql first. All departure and arrival times are UTC.
-- Expected output lists every row. Prices are in EUR.

-- Connect to the Flights database before running this file.

-- Exercise 01. Find scheduled Munich-to-New York itineraries departing on 10 April 2027 UTC.
-- Allow at most three flights, 45 to 360 minutes between flights and no repeated
-- city. Use relational division to find free seats that have all properties in
-- requested_booking_properties. Every leg must offer at least one such seat.
-- Return each itinerary once with flight numbers, route, departure, arrival,
-- flying minutes and elapsed minutes. Sort by arrival and flight numbers.
-- Write your query here.

-- Expected result with the demo data (5 rows)
-- Flights | Route | Departure | Arrival | Flying minutes | Elapsed minutes
-- 1 > 5 | Munich > Berlin > New York | 2027-04-10T06:00:00 | 2027-04-10T17:20:00 | 590 | 680
-- 3 > 10 | Munich > London > New York | 2027-04-10T07:15:00 | 2027-04-10T18:50:00 | 625 | 695
-- 3 > 12 > 13 | Munich > London > Lisbon > New York | 2027-04-10T07:15:00 | 2027-04-10T22:05:00 | 750 | 890
-- 2 > 8 > 17 | Munich > Amsterdam > Toronto > New York | 2027-04-10T06:20:00 | 2027-04-10T23:20:00 | 685 | 1020
-- 3 > 11 > 17 | Munich > London > Toronto > New York | 2027-04-10T07:15:00 | 2027-04-10T23:20:00 | 710 | 965

-- Exercise 02. Use the same Munich-to-New York travel rules with a new request: a row 2
-- aisle seat with a vegetarian meal on every flight. Put these three properties
-- in an inline VALUES list and use division. Choose the cheapest eligible
-- seat on each flight, breaking price ties with the smaller seat ID. Return
-- flight numbers, route, arrival, total fare in EUR and a booking plan listing
-- flight/seat pairs. Sort by total fare, arrival and flight numbers.
-- Write your query here.

-- Expected result with the demo data (7 rows)
-- Flights | Route | Arrival | Total fare EUR | Booking plan
-- 2 > 7 | Munich > Amsterdam > New York | 2027-04-10T18:55:00 | 545.00 | 2/22 > 7/23
-- 1 > 5 | Munich > Berlin > New York | 2027-04-10T17:20:00 | 555.00 | 1/22 > 5/22
-- 3 > 10 | Munich > London > New York | 2027-04-10T18:50:00 | 557.50 | 3/22 > 10/23
-- 1 > 6 > 7 | Munich > Berlin > Amsterdam > New York | 2027-04-10T18:55:00 | 687.50 | 1/22 > 6/23 > 7/23
-- 2 > 8 > 17 | Munich > Amsterdam > Toronto > New York | 2027-04-10T23:20:00 | 732.50 | 2/22 > 8/22 > 17/22
-- 3 > 11 > 17 | Munich > London > Toronto > New York | 2027-04-10T23:20:00 | 745.00 | 3/22 > 11/22 > 17/22
-- 3 > 12 > 13 | Munich > London > Lisbon > New York | 2027-04-10T22:05:00 | 750.00 | 3/22 > 12/22 > 13/23
