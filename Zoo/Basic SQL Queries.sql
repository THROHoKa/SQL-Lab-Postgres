-- Worked solutions. Run Zoo.sql and select the Zoo database.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Zoo database before running this file.

-- Zoo | Basic SQL Queries
-- Run Zoo.sql first.

-- Single-table queries

-- Exercise 01. Show each animal's name in uppercase and extract its birth year.
-- Return: Animal, Birth year.
SELECT UPPER(Name) AS Animal, EXTRACT(YEAR FROM Birthday) AS "Birth year"
FROM Animal
ORDER BY Name;
-- Expected result with the demo data (24 rows)
-- Animal | Birth year
-- ATLAS THE LION | 2017
-- BRAMBLE THE RABBIT | 2023
-- BROOK THE OTTER | 2020
-- CLOVER THE PONY | 2017
-- DOT THE FIELD CRICKET | 2026
-- ECHO THE BARN OWL | 2021
-- FERN THE ANTELOPE | 2021
-- FIG THE CAPUCHIN | 2022
-- FLICK THE RAT SNAKE | 2020
-- GINGER THE RED DEER | 2021
-- HOPPER THE HARE | 2023
-- JADE THE GECKO | 2023
-- MAPLE THE ZEBRA | 2020
-- MILO THE MEERKAT | 2021
-- MOSS THE TORTOISE | 2006
-- NIBBLES THE MOUSE | 2025
-- OLIVE THE CAPUCHIN | 2019
-- PEARL THE LION | 2019
-- PIP THE QUAIL | 2024
-- REED THE HERON | 2022
-- RIPPLE THE PERCH | 2023
-- SKYE THE GOLDEN EAGLE | 2018
-- SOOT THE RAT | 2024
-- WILLOW THE PONY | 2016

-- Exercise 02. Show each compound's area in square metres and square feet. Use 10.7639 square feet
-- per square metre and display two decimal places.
-- Return: Compound, Square metres, Square feet.
SELECT Name AS Compound, Size AS "Square metres",
       CAST(Size * 10.7639 AS decimal(12, 2)) AS "Square feet"
FROM Compound
ORDER BY Size DESC, Name;
-- Expected result with the demo data (9 rows)
-- Compound | Square metres | Square feet
-- Savannah | 1800.00 | 19375.02
-- Grassland Paddock | 1500.00 | 16145.85
-- Pony Yard | 1100.00 | 11840.29
-- Wetlands | 950.00 | 10225.71
-- Meadow Reserve | 750.00 | 8072.93
-- Primate House | 580.00 | 6243.06
-- Bird House | 420.00 | 4520.84
-- Reptile House | 310.00 | 3336.81
-- Nocturnal House | 220.00 | 2368.06

-- Exercise 03. Build one label per food in the form 'Food (category)'. Show the category in
-- lowercase.
-- Return: Food label.
SELECT CONCAT(Name, ' (', LOWER(Category), ')') AS "Food label"
FROM Food
ORDER BY Category, Name;
-- Expected result with the demo data (15 rows)
-- Food label
-- Seaweed (aquatic plant)
-- Freshwater Fish (fish)
-- Grass (forage)
-- Hay (forage)
-- Oats (grain)
-- Seeds (grain)
-- Cricket (invertebrate)
-- Mealworm (invertebrate)
-- Beef (meat)
-- Mouse (meat)
-- Quail (meat)
-- Apple (produce)
-- Banana (produce)
-- Carrot (produce)
-- Leafy Greens (produce)

-- Exercise 04. Show each stable's parent compound, local stable number, and a label of the form
-- 'Compound / Stable number'.
-- Return: Compound, Stable number, Stable label.
SELECT CompoundName AS Compound, StableNumber AS "Stable number",
       CONCAT(CompoundName, ' / ', StableNumber) AS "Stable label"
FROM Stable
ORDER BY CompoundName, StableNumber;
-- Expected result with the demo data (11 rows)
-- Compound | Stable number | Stable label
-- Bird House | 1 | Bird House / 1
-- Bird House | 2 | Bird House / 2
-- Grassland Paddock | 1 | Grassland Paddock / 1
-- Grassland Paddock | 2 | Grassland Paddock / 2
-- Pony Yard | 1 | Pony Yard / 1
-- Pony Yard | 2 | Pony Yard / 2
-- Pony Yard | 3 | Pony Yard / 3
-- Primate House | 1 | Primate House / 1
-- Primate House | 2 | Primate House / 2
-- Primate House | 3 | Primate House / 3
-- Reptile House | 1 | Reptile House / 1

-- INNER JOIN with two tables

-- Exercise 05. Join compounds and keepers. Show each compound, the keeper assigned to it, and its
-- area.
-- Return: Compound, Keeper, Square metres.
SELECT c.Name AS Compound, k.Name AS Keeper, c.Size AS "Square metres"
FROM Compound AS c
INNER JOIN Keeper AS k ON k.Name = c.KeeperName
ORDER BY k.Name, c.Name;
-- Expected result with the demo data (9 rows)
-- Compound | Keeper | Square metres
-- Grassland Paddock | Avery Brooks | 1500.00
-- Savannah | Avery Brooks | 1800.00
-- Meadow Reserve | Casey Shaw | 750.00
-- Wetlands | Casey Shaw | 950.00
-- Reptile House | Jordan Patel | 310.00
-- Primate House | Morgan Reed | 580.00
-- Bird House | Robin Chen | 420.00
-- Nocturnal House | Robin Chen | 220.00
-- Pony Yard | Taylor Ellis | 1100.00

-- Exercise 06. Join animals and health certificates. For animals with certificates, show the
-- animal name and certificate creation date.
-- Return: Animal, Certificate date.
SELECT a.Name AS Animal, h.CreatedOn AS "Certificate date"
FROM Animal AS a
INNER JOIN HealthCertificate AS h ON h.CertID = a.HealthCertificateID
ORDER BY h.CreatedOn, a.Name;
-- Expected result with the demo data (10 rows)
-- Animal | Certificate date
-- Atlas the Lion | 2026-01-12
-- Maple the Zebra | 2026-02-08
-- Echo the Barn Owl | 2026-03-02
-- Skye the Golden Eagle | 2026-03-02
-- Olive the Capuchin | 2026-05-04
-- Flick the Rat Snake | 2026-05-20
-- Clover the Pony | 2026-06-12
-- Willow the Pony | 2026-06-12
-- Brook the Otter | 2026-08-08
-- Ginger the Red Deer | 2026-09-09

-- INNER JOIN with three tables

-- Exercise 07. Join animals, compounds, and keepers. Show the animal, where it lives, and the
-- keeper assigned to that compound.
-- Return: Animal, Compound, Keeper.
SELECT a.Name AS Animal, c.Name AS Compound, k.Name AS Keeper
FROM Animal AS a
INNER JOIN Compound AS c ON c.Name = a.CompoundName
INNER JOIN Keeper AS k ON k.Name = c.KeeperName
ORDER BY c.Name, a.Name;
-- Expected result with the demo data (24 rows)
-- Animal | Compound | Keeper
-- Echo the Barn Owl | Bird House | Robin Chen
-- Pip the Quail | Bird House | Robin Chen
-- Skye the Golden Eagle | Bird House | Robin Chen
-- Fern the Antelope | Grassland Paddock | Avery Brooks
-- Maple the Zebra | Grassland Paddock | Avery Brooks
-- Ginger the Red Deer | Meadow Reserve | Casey Shaw
-- Hopper the Hare | Meadow Reserve | Casey Shaw
-- Dot the Field Cricket | Nocturnal House | Robin Chen
-- Nibbles the Mouse | Nocturnal House | Robin Chen
-- Soot the Rat | Nocturnal House | Robin Chen
-- Bramble the Rabbit | Pony Yard | Taylor Ellis
-- Clover the Pony | Pony Yard | Taylor Ellis
-- Willow the Pony | Pony Yard | Taylor Ellis
-- Fig the Capuchin | Primate House | Morgan Reed
-- Olive the Capuchin | Primate House | Morgan Reed
-- Flick the Rat Snake | Reptile House | Jordan Patel
-- Jade the Gecko | Reptile House | Jordan Patel
-- Moss the Tortoise | Reptile House | Jordan Patel
-- Atlas the Lion | Savannah | Avery Brooks
-- Milo the Meerkat | Savannah | Avery Brooks
-- Pearl the Lion | Savannah | Avery Brooks
-- Brook the Otter | Wetlands | Casey Shaw
-- Reed the Heron | Wetlands | Casey Shaw
-- Ripple the Perch | Wetlands | Casey Shaw

-- Exercise 08. Join Eats, Animal, and Food to show the animal's name, food name, and food category
-- for every recorded diet entry.
-- Return: Animal, Food, Food category.
SELECT a.Name AS Animal, f.Name AS Food, f.Category AS "Food category"
FROM Eats AS e
INNER JOIN Animal AS a ON a.Name = e.AnimalName
INNER JOIN Food AS f ON f.Name = e.FoodName
ORDER BY a.Name, f.Category, f.Name;
-- Expected result with the demo data (43 rows)
-- Animal | Food | Food category
-- Atlas the Lion | Beef | Meat
-- Bramble the Rabbit | Hay | Forage
-- Bramble the Rabbit | Carrot | Produce
-- Brook the Otter | Freshwater Fish | Fish
-- Clover the Pony | Hay | Forage
-- Clover the Pony | Apple | Produce
-- Clover the Pony | Carrot | Produce
-- Dot the Field Cricket | Leafy Greens | Produce
-- Echo the Barn Owl | Mouse | Meat
-- Fern the Antelope | Grass | Forage
-- Fern the Antelope | Hay | Forage
-- Fig the Capuchin | Apple | Produce
-- Fig the Capuchin | Banana | Produce
-- Flick the Rat Snake | Mouse | Meat
-- Flick the Rat Snake | Quail | Meat
-- Ginger the Red Deer | Grass | Forage
-- Ginger the Red Deer | Apple | Produce
-- Jade the Gecko | Cricket | Invertebrate
-- Jade the Gecko | Mealworm | Invertebrate
-- Maple the Zebra | Grass | Forage
-- Maple the Zebra | Hay | Forage
-- Milo the Meerkat | Cricket | Invertebrate
-- Milo the Meerkat | Mealworm | Invertebrate
-- Moss the Tortoise | Carrot | Produce
-- Moss the Tortoise | Leafy Greens | Produce
-- Nibbles the Mouse | Seeds | Grain
-- Nibbles the Mouse | Cricket | Invertebrate
-- Olive the Capuchin | Mealworm | Invertebrate
-- Olive the Capuchin | Apple | Produce
-- Olive the Capuchin | Banana | Produce
-- Pearl the Lion | Beef | Meat
-- Pip the Quail | Seeds | Grain
-- Pip the Quail | Mealworm | Invertebrate
-- Reed the Heron | Freshwater Fish | Fish
-- Ripple the Perch | Mealworm | Invertebrate
-- Skye the Golden Eagle | Mouse | Meat
-- Skye the Golden Eagle | Quail | Meat
-- Soot the Rat | Oats | Grain
-- Soot the Rat | Cricket | Invertebrate
-- Willow the Pony | Hay | Forage
-- Willow the Pony | Oats | Grain
-- Willow the Pony | Apple | Produce
-- Willow the Pony | Carrot | Produce

-- Relishes joins to Animal twice, once for each role.
-- Exercise 09. Read the Relishes table with two Animal aliases. Show each hunter and prey,
-- including the compound where each lives.
-- Return: Hunter, Prey, Hunter compound, Prey compound.
SELECT hunter.Name AS Hunter, prey.Name AS Prey,
       hunter.CompoundName AS "Hunter compound", prey.CompoundName AS "Prey compound"
FROM Relishes AS r
INNER JOIN Animal AS hunter ON hunter.Name = r.HunterName
INNER JOIN Animal AS prey ON prey.Name = r.PreyName
ORDER BY hunter.Name, prey.Name;
-- Expected result with the demo data (16 rows)
-- Hunter | Prey | Hunter compound | Prey compound
-- Atlas the Lion | Fern the Antelope | Savannah | Grassland Paddock
-- Atlas the Lion | Maple the Zebra | Savannah | Grassland Paddock
-- Brook the Otter | Ripple the Perch | Wetlands | Wetlands
-- Echo the Barn Owl | Nibbles the Mouse | Bird House | Nocturnal House
-- Echo the Barn Owl | Soot the Rat | Bird House | Nocturnal House
-- Flick the Rat Snake | Nibbles the Mouse | Reptile House | Nocturnal House
-- Flick the Rat Snake | Pip the Quail | Reptile House | Bird House
-- Jade the Gecko | Dot the Field Cricket | Reptile House | Nocturnal House
-- Milo the Meerkat | Dot the Field Cricket | Savannah | Nocturnal House
-- Nibbles the Mouse | Dot the Field Cricket | Nocturnal House | Nocturnal House
-- Pearl the Lion | Fern the Antelope | Savannah | Grassland Paddock
-- Pip the Quail | Dot the Field Cricket | Bird House | Nocturnal House
-- Reed the Heron | Ripple the Perch | Wetlands | Wetlands
-- Skye the Golden Eagle | Flick the Rat Snake | Bird House | Reptile House
-- Skye the Golden Eagle | Pip the Quail | Bird House | Bird House
-- Soot the Rat | Dot the Field Cricket | Nocturnal House | Nocturnal House

-- Self-join: pairs of animals that share a compound.
-- Comparing names with < avoids self-pairs and mirrored pairs.
-- Exercise 10. Use a self-join to list each pair of animals sharing a compound. Avoid self-pairs
-- and reversed duplicates.
-- Return: Compound, Animal A, Animal B.
SELECT a.CompoundName AS Compound, a.Name AS "Animal A", b.Name AS "Animal B"
FROM Animal AS a
INNER JOIN Animal AS b ON b.CompoundName = a.CompoundName AND a.Name < b.Name
ORDER BY a.CompoundName, a.Name, b.Name;
-- Expected result with the demo data (21 rows)
-- Compound | Animal A | Animal B
-- Bird House | Echo the Barn Owl | Pip the Quail
-- Bird House | Echo the Barn Owl | Skye the Golden Eagle
-- Bird House | Pip the Quail | Skye the Golden Eagle
-- Grassland Paddock | Fern the Antelope | Maple the Zebra
-- Meadow Reserve | Ginger the Red Deer | Hopper the Hare
-- Nocturnal House | Dot the Field Cricket | Nibbles the Mouse
-- Nocturnal House | Dot the Field Cricket | Soot the Rat
-- Nocturnal House | Nibbles the Mouse | Soot the Rat
-- Pony Yard | Bramble the Rabbit | Clover the Pony
-- Pony Yard | Bramble the Rabbit | Willow the Pony
-- Pony Yard | Clover the Pony | Willow the Pony
-- Primate House | Fig the Capuchin | Olive the Capuchin
-- Reptile House | Flick the Rat Snake | Jade the Gecko
-- Reptile House | Flick the Rat Snake | Moss the Tortoise
-- Reptile House | Jade the Gecko | Moss the Tortoise
-- Savannah | Atlas the Lion | Milo the Meerkat
-- Savannah | Atlas the Lion | Pearl the Lion
-- Savannah | Milo the Meerkat | Pearl the Lion
-- Wetlands | Brook the Otter | Reed the Heron
-- Wetlands | Brook the Otter | Ripple the Perch
-- Wetlands | Reed the Heron | Ripple the Perch

