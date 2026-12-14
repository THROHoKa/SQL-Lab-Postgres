-- Zoo | Division SQL Queries | Worked solution
-- Run Zoo.sql first. Expected output lists every row.

-- Connect to the Zoo database before running this file.

-- Relational division: animals that eat ALL three foods listed below.
-- Exercise 01. Use two EXCEPT operations and an inline list to find animals recorded as eating all
-- of Apple, Carrot, and Hay.
-- Return: Animal.
WITH MissingFoods AS (
    SELECT a.Name, required.FoodName
    FROM Animal AS a
    CROSS JOIN (VALUES ('Apple'), ('Carrot'), ('Hay')) AS required(FoodName)

    EXCEPT

    SELECT e.AnimalName, e.FoodName
    FROM Eats AS e
)
SELECT Name AS Animal FROM Animal

EXCEPT

SELECT Name FROM MissingFoods
ORDER BY Animal;
-- Expected result with the demo data (2 rows)
-- Animal
-- Clover the Pony
-- Willow the Pony
