-- Zoo | Recursion SQL Queries | Exercise
-- Run Zoo.sql first. Expected output lists every row.

-- Connect to the Zoo database before running this file.

-- Exercise 01. Use a recursive CTE to follow prey from Skye the Golden Eagle. Show depth and the
-- complete path, and prevent an animal from appearing twice on one path.
-- Return: Depth, Animal, Predator to prey.
-- Write your query here.

-- Expected result with the demo data (8 rows)
-- Depth | Animal | Predator to prey
-- 0 | Skye the Golden Eagle | Skye the Golden Eagle
-- 1 | Flick the Rat Snake | Skye the Golden Eagle > Flick the Rat Snake
-- 1 | Pip the Quail | Skye the Golden Eagle > Pip the Quail
-- 2 | Nibbles the Mouse | Skye the Golden Eagle > Flick the Rat Snake > Nibbles the Mouse
-- 2 | Pip the Quail | Skye the Golden Eagle > Flick the Rat Snake > Pip the Quail
-- 2 | Dot the Field Cricket | Skye the Golden Eagle > Pip the Quail > Dot the Field Cricket
-- 3 | Dot the Field Cricket | Skye the Golden Eagle > Flick the Rat Snake > Nibbles the Mouse > Dot the Field Cricket
-- 3 | Dot the Field Cricket | Skye the Golden Eagle > Flick the Rat Snake > Pip the Quail > Dot the Field Cricket
