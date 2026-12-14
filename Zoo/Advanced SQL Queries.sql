-- Worked solutions. Run Zoo.sql and select the Zoo database.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Zoo database before running this file.

-- Zoo | Advanced SQL Queries
-- Run Zoo.sql first.

-- Single-table aggregation

-- Exercise 01. Count the animals housed in each compound.
-- Return: Compound, Animals.
SELECT CompoundName AS Compound, COUNT(Name) AS Animals
FROM Animal
GROUP BY CompoundName
ORDER BY Animals DESC, CompoundName;
-- Expected result with the demo data (9 rows)
-- Compound | Animals
-- Bird House | 3
-- Nocturnal House | 3
-- Pony Yard | 3
-- Reptile House | 3
-- Savannah | 3
-- Wetlands | 3
-- Grassland Paddock | 2
-- Meadow Reserve | 2
-- Primate House | 2

-- Exercise 02. Sum the area of each keeper's assigned compounds in square metres.
-- Return: Keeper, Total square metres.
SELECT KeeperName AS Keeper, CAST(SUM(Size) AS decimal(12, 2)) AS "Total square metres"
FROM Compound
GROUP BY KeeperName
ORDER BY "Total square metres" DESC, KeeperName;
-- Expected result with the demo data (6 rows)
-- Keeper | Total square metres
-- Avery Brooks | 3300.00
-- Casey Shaw | 1700.00
-- Taylor Ellis | 1100.00
-- Robin Chen | 640.00
-- Morgan Reed | 580.00
-- Jordan Patel | 310.00

-- Exercise 03. Count the foods in each food category.
-- Return: Food category, Foods.
SELECT Category AS "Food category", COUNT(Name) AS Foods
FROM Food
GROUP BY Category
ORDER BY Category;
-- Expected result with the demo data (7 rows)
-- Food category | Foods
-- Aquatic Plant | 1
-- Fish | 1
-- Forage | 2
-- Grain | 2
-- Invertebrate | 2
-- Meat | 3
-- Produce | 4

-- Aggregation after a join

-- Exercise 04. Join keepers, compounds, and animals. Count the animals housed in compounds
-- assigned to each keeper.
-- Return: Keeper, Animals.
SELECT k.Name AS Keeper, COUNT(a.Name) AS Animals
FROM Keeper AS k
INNER JOIN Compound AS c ON c.KeeperName = k.Name
INNER JOIN Animal AS a ON a.CompoundName = c.Name
GROUP BY k.Name
ORDER BY Animals DESC, k.Name;
-- Expected result with the demo data (6 rows)
-- Keeper | Animals
-- Robin Chen | 6
-- Avery Brooks | 5
-- Casey Shaw | 5
-- Jordan Patel | 3
-- Taylor Ellis | 3
-- Morgan Reed | 2

-- An animal can eat more than one food in the same category.
-- Exercise 05. Join Food and Eats. Count distinct animals per food category so an animal eating
-- several foods in that category counts only once.
-- Return: Food category, Animals.
SELECT f.Category AS "Food category", COUNT(DISTINCT e.AnimalName) AS Animals
FROM Food AS f
INNER JOIN Eats AS e ON e.FoodName = f.Name
GROUP BY f.Category
ORDER BY Animals DESC, f.Category;
-- Expected result with the demo data (6 rows)
-- Food category | Animals
-- Produce | 8
-- Invertebrate | 7
-- Forage | 6
-- Meat | 5
-- Grain | 4
-- Fish | 2

-- Nested aggregation: sum compound area per keeper, then average the keeper totals.
-- Exercise 06. Sum assigned compound area per keeper, then average the keeper totals. Include only
-- keepers with an assignment.
-- Return: Average assigned area per keeper.
WITH RECURSIVE AreaPerKeeper AS (
    SELECT KeeperName, SUM(Size) AS TotalArea
    FROM Compound
    GROUP BY KeeperName
)
SELECT CAST(AVG(TotalArea) AS decimal(12, 2)) AS "Average assigned area per keeper"
FROM AreaPerKeeper;
-- Expected result with the demo data (1 row)
-- Average assigned area per keeper
-- 1271.67

-- Count food preferences per animal first, including animals with zero records.
-- Exercise 07. Count recorded food preferences per animal, including zero, and average the
-- resulting counts.
-- Return: Average foods per animal.
WITH RECURSIVE FoodsPerAnimal AS (
    SELECT a.Name, COUNT(e.FoodName) AS FoodCount
    FROM Animal AS a
    LEFT JOIN Eats AS e ON e.AnimalName = a.Name
    GROUP BY a.Name
)
SELECT CAST(AVG(CAST(FoodCount AS decimal(12, 2))) AS decimal(12, 2)) AS "Average foods per animal"
FROM FoodsPerAnimal;
-- Expected result with the demo data (1 row)
-- Average foods per animal
-- 1.79

-- LEFT JOIN: all animals, including those with no health certificate.
-- Exercise 08. List all animals with their certificate date and a status showing whether a
-- certificate is recorded.
-- Return: Animal, Certificate date, Status.
SELECT a.Name AS Animal, h.CreatedOn AS "Certificate date",
       CASE WHEN h.CertID IS NULL THEN 'No certificate' ELSE 'Certificate recorded' END AS Status
FROM Animal AS a
LEFT JOIN HealthCertificate AS h ON h.CertID = a.HealthCertificateID
ORDER BY Status, a.Name;
-- Expected result with the demo data (24 rows)
-- Animal | Certificate date | Status
-- Atlas the Lion | 2026-01-12 | Certificate recorded
-- Brook the Otter | 2026-08-08 | Certificate recorded
-- Clover the Pony | 2026-06-12 | Certificate recorded
-- Echo the Barn Owl | 2026-03-02 | Certificate recorded
-- Flick the Rat Snake | 2026-05-20 | Certificate recorded
-- Ginger the Red Deer | 2026-09-09 | Certificate recorded
-- Maple the Zebra | 2026-02-08 | Certificate recorded
-- Olive the Capuchin | 2026-05-04 | Certificate recorded
-- Skye the Golden Eagle | 2026-03-02 | Certificate recorded
-- Willow the Pony | 2026-06-12 | Certificate recorded
-- Bramble the Rabbit | NULL | No certificate
-- Dot the Field Cricket | NULL | No certificate
-- Fern the Antelope | NULL | No certificate
-- Fig the Capuchin | NULL | No certificate
-- Hopper the Hare | NULL | No certificate
-- Jade the Gecko | NULL | No certificate
-- Milo the Meerkat | NULL | No certificate
-- Moss the Tortoise | NULL | No certificate
-- Nibbles the Mouse | NULL | No certificate
-- Pearl the Lion | NULL | No certificate
-- Pip the Quail | NULL | No certificate
-- Reed the Heron | NULL | No certificate
-- Ripple the Perch | NULL | No certificate
-- Soot the Rat | NULL | No certificate

-- Keepers without compounds appear with a count of zero.
-- Exercise 09. List all keepers and their compound counts, including keepers with no compounds.
-- Return: Keeper, Compounds.
SELECT k.Name AS Keeper, COUNT(c.Name) AS Compounds
FROM Keeper AS k
LEFT JOIN Compound AS c ON c.KeeperName = k.Name
GROUP BY k.Name
ORDER BY Compounds, k.Name;
-- Expected result with the demo data (7 rows)
-- Keeper | Compounds
-- Sam Carter | 0
-- Jordan Patel | 1
-- Morgan Reed | 1
-- Taylor Ellis | 1
-- Avery Brooks | 2
-- Casey Shaw | 2
-- Robin Chen | 2

-- Compounds without stables remain in the result.
-- Exercise 10. List all compounds and their stable counts, including compounds with no stables.
-- Return: Compound, Stables.
SELECT c.Name AS Compound, COUNT(s.StableNumber) AS Stables
FROM Compound AS c
LEFT JOIN Stable AS s ON s.CompoundName = c.Name
GROUP BY c.Name
ORDER BY Stables, c.Name;
-- Expected result with the demo data (9 rows)
-- Compound | Stables
-- Meadow Reserve | 0
-- Nocturnal House | 0
-- Savannah | 0
-- Wetlands | 0
-- Reptile House | 1
-- Bird House | 2
-- Grassland Paddock | 2
-- Pony Yard | 3
-- Primate House | 3

-- Keep only food with no recorded eater.
-- Exercise 11. Use a LEFT JOIN to find foods with no recorded eater.
-- Return: Unused food, Food category.
SELECT f.Name AS "Unused food", f.Category AS "Food category"
FROM Food AS f
LEFT JOIN Eats AS e ON e.FoodName = f.Name
WHERE e.AnimalName IS NULL
ORDER BY f.Name;
-- Expected result with the demo data (1 row)
-- Unused food | Food category
-- Seaweed | Aquatic Plant
