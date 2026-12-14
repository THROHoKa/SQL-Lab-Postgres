-- Zoo | Advanced SQL exercises
-- Run Zoo.sql and select the Zoo database.

-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Zoo database before running this file.

-- Exercise 01. Count the animals housed in each compound.
-- Return: Compound, Animals.
-- Write your query here.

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
-- Write your query here.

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
-- Write your query here.

-- Expected result with the demo data (7 rows)
-- Food category | Foods
-- Aquatic Plant | 1
-- Fish | 1
-- Forage | 2
-- Grain | 2
-- Invertebrate | 2
-- Meat | 3
-- Produce | 4

-- Exercise 04. Join keepers, compounds, and animals. Count the animals housed in compounds
-- assigned to each keeper.
-- Return: Keeper, Animals.
-- Write your query here.

-- Expected result with the demo data (6 rows)
-- Keeper | Animals
-- Robin Chen | 6
-- Avery Brooks | 5
-- Casey Shaw | 5
-- Jordan Patel | 3
-- Taylor Ellis | 3
-- Morgan Reed | 2

-- Exercise 05. Join Food and Eats. Count distinct animals per food category so an animal eating
-- several foods in that category counts only once.
-- Return: Food category, Animals.
-- Write your query here.

-- Expected result with the demo data (6 rows)
-- Food category | Animals
-- Produce | 8
-- Invertebrate | 7
-- Forage | 6
-- Meat | 5
-- Grain | 4
-- Fish | 2

-- Exercise 06. Sum assigned compound area per keeper, then average the keeper totals. Include only
-- keepers with an assignment.
-- Return: Average assigned area per keeper.
-- Write your query here.

-- Expected result with the demo data (1 row)
-- Average assigned area per keeper
-- 1271.67

-- Exercise 07. Count recorded food preferences per animal, including zero, and average the
-- resulting counts.
-- Return: Average foods per animal.
-- Write your query here.

-- Expected result with the demo data (1 row)
-- Average foods per animal
-- 1.79

-- Exercise 08. List all animals with their certificate date and a status showing whether a
-- certificate is recorded.
-- Return: Animal, Certificate date, Status.
-- Write your query here.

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

-- Exercise 09. List all keepers and their compound counts, including keepers with no compounds.
-- Return: Keeper, Compounds.
-- Write your query here.

-- Expected result with the demo data (7 rows)
-- Keeper | Compounds
-- Sam Carter | 0
-- Jordan Patel | 1
-- Morgan Reed | 1
-- Taylor Ellis | 1
-- Avery Brooks | 2
-- Casey Shaw | 2
-- Robin Chen | 2

-- Exercise 10. List all compounds and their stable counts, including compounds with no stables.
-- Return: Compound, Stables.
-- Write your query here.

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

-- Exercise 11. Use a LEFT JOIN to find foods with no recorded eater.
-- Return: Unused food, Food category.
-- Write your query here.

-- Expected result with the demo data (1 row)
-- Unused food | Food category
-- Seaweed | Aquatic Plant
