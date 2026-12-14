-- Animals | Recursion SQL Queries
-- Food-chain exercises adapted from the Animals task referenced in task.txt.
-- Run Animals.sql first. Expected results are based on the provided demo data.

-- Connect to the Animals database before running this file.

-- Exercise 01. Find what each animal eats directly or indirectly. Start with the recorded pairs,
-- follow the animal at the end of each path, and return each hunter-food pair once.
-- Return: Animal, Food.
WITH RECURSIVE FoodChain AS (
    SELECT animal AS Hunter, eats AS Food, 1 AS Depth
    FROM animal_eats

    UNION ALL

    SELECT chain.Hunter, edge.eats, chain.Depth + 1
    FROM FoodChain AS chain
    INNER JOIN animal_eats AS edge ON edge.animal = chain.Food
)
SELECT DISTINCT Hunter AS Animal, Food
FROM FoodChain
ORDER BY Animal, Food;
-- Expected result with the demo data (119 rows)
-- Animal | Food
-- American Bullfrog | Beetle
-- American Bullfrog | Crayfish
-- American Bullfrog | Dragonfly
-- American Bullfrog | Grasshopper
-- Bluegill | Daphnia
-- Bluegill | Mayfly Nymph
-- Bluegill | Midge Larva
-- Eastern Cottontail | Bark
-- Eastern Cottontail | Clover
-- Eastern Cottontail | Grasses
-- Garter Snake | American Bullfrog
-- Garter Snake | Beetle
-- Garter Snake | Crayfish
-- Garter Snake | Dragonfly
-- Garter Snake | Earthworm
-- Garter Snake | Grasshopper
-- Garter Snake | Minnow
-- Garter Snake | Slug
-- Great Blue Heron | American Bullfrog
-- Great Blue Heron | Beetle
-- Great Blue Heron | Bluegill
-- Great Blue Heron | Crayfish
-- Great Blue Heron | Daphnia
-- Great Blue Heron | Dragonfly
-- Great Blue Heron | Earthworm
-- Great Blue Heron | Garter Snake
-- Great Blue Heron | Grass Seeds
-- Great Blue Heron | Grasses
-- Great Blue Heron | Grasshopper
-- Great Blue Heron | Mayfly Nymph
-- Great Blue Heron | Meadow Vole
-- Great Blue Heron | Midge Larva
-- Great Blue Heron | Minnow
-- Great Blue Heron | Sedges
-- Great Blue Heron | Slug
-- Great Blue Heron | Yellow Perch
-- Great Horned Owl | Acorns
-- Great Horned Owl | American Bullfrog
-- Great Horned Owl | Bark
-- Great Horned Owl | Beetle
-- Great Horned Owl | Berries
-- Great Horned Owl | Clover
-- Great Horned Owl | Crayfish
-- Great Horned Owl | Dragonfly
-- Great Horned Owl | Earthworm
-- Great Horned Owl | Eastern Cottontail
-- Great Horned Owl | Garter Snake
-- Great Horned Owl | Grass Seeds
-- Great Horned Owl | Grasses
-- Great Horned Owl | Grasshopper
-- Great Horned Owl | Meadow Vole
-- Great Horned Owl | Minnow
-- Great Horned Owl | Sedges
-- Great Horned Owl | Slug
-- Great Horned Owl | White-footed Mouse
-- Largemouth Bass | American Bullfrog
-- Largemouth Bass | Beetle
-- Largemouth Bass | Bluegill
-- Largemouth Bass | Crayfish
-- Largemouth Bass | Daphnia
-- Largemouth Bass | Dragonfly
-- Largemouth Bass | Grasshopper
-- Largemouth Bass | Mayfly Nymph
-- Largemouth Bass | Midge Larva
-- Largemouth Bass | Minnow
-- Largemouth Bass | Yellow Perch
-- Meadow Vole | Grass Seeds
-- Meadow Vole | Grasses
-- Meadow Vole | Sedges
-- Northern Pike | American Bullfrog
-- Northern Pike | Beetle
-- Northern Pike | Bluegill
-- Northern Pike | Crayfish
-- Northern Pike | Daphnia
-- Northern Pike | Dragonfly
-- Northern Pike | Grasshopper
-- Northern Pike | Mayfly Nymph
-- Northern Pike | Midge Larva
-- Northern Pike | Minnow
-- Northern Pike | Yellow Perch
-- Red Fox | Acorns
-- Red Fox | Bark
-- Red Fox | Beetle
-- Red Fox | Berries
-- Red Fox | Clover
-- Red Fox | Eastern Cottontail
-- Red Fox | Grass Seeds
-- Red Fox | Grasses
-- Red Fox | Grasshopper
-- Red Fox | Meadow Vole
-- Red Fox | Sedges
-- Red Fox | White-footed Mouse
-- Red-tailed Hawk | Acorns
-- Red-tailed Hawk | American Bullfrog
-- Red-tailed Hawk | Bark
-- Red-tailed Hawk | Beetle
-- Red-tailed Hawk | Berries
-- Red-tailed Hawk | Clover
-- Red-tailed Hawk | Crayfish
-- Red-tailed Hawk | Dragonfly
-- Red-tailed Hawk | Earthworm
-- Red-tailed Hawk | Eastern Cottontail
-- Red-tailed Hawk | Garter Snake
-- Red-tailed Hawk | Grass Seeds
-- Red-tailed Hawk | Grasses
-- Red-tailed Hawk | Grasshopper
-- Red-tailed Hawk | Meadow Vole
-- Red-tailed Hawk | Minnow
-- Red-tailed Hawk | Sedges
-- Red-tailed Hawk | Slug
-- Red-tailed Hawk | White-footed Mouse
-- White-footed Mouse | Acorns
-- White-footed Mouse | Beetle
-- White-footed Mouse | Berries
-- White-footed Mouse | Grass Seeds
-- Yellow Perch | Crayfish
-- Yellow Perch | Daphnia
-- Yellow Perch | Mayfly Nymph
-- Yellow Perch | Minnow

-- Exercise 02. Add the path length and label each row Direct or Indirect. If a pair is reachable
-- by paths of different lengths, retain those lengths separately.
-- Return: Animal, Food, Depth, Relationship.
WITH RECURSIVE FoodChain AS (
    SELECT animal AS Hunter, eats AS Food, 1 AS Depth
    FROM animal_eats

    UNION ALL

    SELECT chain.Hunter, edge.eats, chain.Depth + 1
    FROM FoodChain AS chain
    INNER JOIN animal_eats AS edge ON edge.animal = chain.Food
)
SELECT DISTINCT Hunter AS Animal, Food, Depth,
       CASE WHEN Depth = 1 THEN 'Direct' ELSE 'Indirect' END AS Relationship
FROM FoodChain
ORDER BY Animal, Food, Depth;
-- Expected result with the demo data (137 rows)
-- Animal | Food | Depth | Relationship
-- American Bullfrog | Beetle | 1 | Direct
-- American Bullfrog | Crayfish | 1 | Direct
-- American Bullfrog | Dragonfly | 1 | Direct
-- American Bullfrog | Grasshopper | 1 | Direct
-- Bluegill | Daphnia | 1 | Direct
-- Bluegill | Mayfly Nymph | 1 | Direct
-- Bluegill | Midge Larva | 1 | Direct
-- Eastern Cottontail | Bark | 1 | Direct
-- Eastern Cottontail | Clover | 1 | Direct
-- Eastern Cottontail | Grasses | 1 | Direct
-- Garter Snake | American Bullfrog | 1 | Direct
-- Garter Snake | Beetle | 2 | Indirect
-- Garter Snake | Crayfish | 2 | Indirect
-- Garter Snake | Dragonfly | 2 | Indirect
-- Garter Snake | Earthworm | 1 | Direct
-- Garter Snake | Grasshopper | 2 | Indirect
-- Garter Snake | Minnow | 1 | Direct
-- Garter Snake | Slug | 1 | Direct
-- Great Blue Heron | American Bullfrog | 1 | Direct
-- Great Blue Heron | American Bullfrog | 2 | Indirect
-- Great Blue Heron | Beetle | 2 | Indirect
-- Great Blue Heron | Beetle | 3 | Indirect
-- Great Blue Heron | Bluegill | 1 | Direct
-- Great Blue Heron | Crayfish | 1 | Direct
-- Great Blue Heron | Crayfish | 2 | Indirect
-- Great Blue Heron | Crayfish | 3 | Indirect
-- Great Blue Heron | Daphnia | 2 | Indirect
-- Great Blue Heron | Dragonfly | 2 | Indirect
-- Great Blue Heron | Dragonfly | 3 | Indirect
-- Great Blue Heron | Earthworm | 2 | Indirect
-- Great Blue Heron | Garter Snake | 1 | Direct
-- Great Blue Heron | Grass Seeds | 2 | Indirect
-- Great Blue Heron | Grasses | 2 | Indirect
-- Great Blue Heron | Grasshopper | 2 | Indirect
-- Great Blue Heron | Grasshopper | 3 | Indirect
-- Great Blue Heron | Mayfly Nymph | 2 | Indirect
-- Great Blue Heron | Meadow Vole | 1 | Direct
-- Great Blue Heron | Midge Larva | 2 | Indirect
-- Great Blue Heron | Minnow | 2 | Indirect
-- Great Blue Heron | Sedges | 2 | Indirect
-- Great Blue Heron | Slug | 2 | Indirect
-- Great Blue Heron | Yellow Perch | 1 | Direct
-- Great Horned Owl | Acorns | 2 | Indirect
-- Great Horned Owl | American Bullfrog | 1 | Direct
-- Great Horned Owl | American Bullfrog | 2 | Indirect
-- Great Horned Owl | Bark | 2 | Indirect
-- Great Horned Owl | Beetle | 1 | Direct
-- Great Horned Owl | Beetle | 2 | Indirect
-- Great Horned Owl | Beetle | 3 | Indirect
-- Great Horned Owl | Berries | 2 | Indirect
-- Great Horned Owl | Clover | 2 | Indirect
-- Great Horned Owl | Crayfish | 2 | Indirect
-- Great Horned Owl | Crayfish | 3 | Indirect
-- Great Horned Owl | Dragonfly | 2 | Indirect
-- Great Horned Owl | Dragonfly | 3 | Indirect
-- Great Horned Owl | Earthworm | 2 | Indirect
-- Great Horned Owl | Eastern Cottontail | 1 | Direct
-- Great Horned Owl | Garter Snake | 1 | Direct
-- Great Horned Owl | Grass Seeds | 2 | Indirect
-- Great Horned Owl | Grasses | 2 | Indirect
-- Great Horned Owl | Grasshopper | 2 | Indirect
-- Great Horned Owl | Grasshopper | 3 | Indirect
-- Great Horned Owl | Meadow Vole | 1 | Direct
-- Great Horned Owl | Minnow | 2 | Indirect
-- Great Horned Owl | Sedges | 2 | Indirect
-- Great Horned Owl | Slug | 2 | Indirect
-- Great Horned Owl | White-footed Mouse | 1 | Direct
-- Largemouth Bass | American Bullfrog | 1 | Direct
-- Largemouth Bass | Beetle | 2 | Indirect
-- Largemouth Bass | Bluegill | 1 | Direct
-- Largemouth Bass | Crayfish | 1 | Direct
-- Largemouth Bass | Crayfish | 2 | Indirect
-- Largemouth Bass | Daphnia | 2 | Indirect
-- Largemouth Bass | Dragonfly | 2 | Indirect
-- Largemouth Bass | Grasshopper | 2 | Indirect
-- Largemouth Bass | Mayfly Nymph | 2 | Indirect
-- Largemouth Bass | Midge Larva | 2 | Indirect
-- Largemouth Bass | Minnow | 1 | Direct
-- Largemouth Bass | Minnow | 2 | Indirect
-- Largemouth Bass | Yellow Perch | 1 | Direct
-- Meadow Vole | Grass Seeds | 1 | Direct
-- Meadow Vole | Grasses | 1 | Direct
-- Meadow Vole | Sedges | 1 | Direct
-- Northern Pike | American Bullfrog | 1 | Direct
-- Northern Pike | Beetle | 2 | Indirect
-- Northern Pike | Bluegill | 1 | Direct
-- Northern Pike | Crayfish | 2 | Indirect
-- Northern Pike | Daphnia | 2 | Indirect
-- Northern Pike | Dragonfly | 2 | Indirect
-- Northern Pike | Grasshopper | 2 | Indirect
-- Northern Pike | Mayfly Nymph | 2 | Indirect
-- Northern Pike | Midge Larva | 2 | Indirect
-- Northern Pike | Minnow | 1 | Direct
-- Northern Pike | Minnow | 2 | Indirect
-- Northern Pike | Yellow Perch | 1 | Direct
-- Red Fox | Acorns | 2 | Indirect
-- Red Fox | Bark | 2 | Indirect
-- Red Fox | Beetle | 1 | Direct
-- Red Fox | Beetle | 2 | Indirect
-- Red Fox | Berries | 1 | Direct
-- Red Fox | Berries | 2 | Indirect
-- Red Fox | Clover | 2 | Indirect
-- Red Fox | Eastern Cottontail | 1 | Direct
-- Red Fox | Grass Seeds | 2 | Indirect
-- Red Fox | Grasses | 2 | Indirect
-- Red Fox | Grasshopper | 1 | Direct
-- Red Fox | Meadow Vole | 1 | Direct
-- Red Fox | Sedges | 2 | Indirect
-- Red Fox | White-footed Mouse | 1 | Direct
-- Red-tailed Hawk | Acorns | 2 | Indirect
-- Red-tailed Hawk | American Bullfrog | 2 | Indirect
-- Red-tailed Hawk | Bark | 2 | Indirect
-- Red-tailed Hawk | Beetle | 2 | Indirect
-- Red-tailed Hawk | Beetle | 3 | Indirect
-- Red-tailed Hawk | Berries | 2 | Indirect
-- Red-tailed Hawk | Clover | 2 | Indirect
-- Red-tailed Hawk | Crayfish | 3 | Indirect
-- Red-tailed Hawk | Dragonfly | 3 | Indirect
-- Red-tailed Hawk | Earthworm | 2 | Indirect
-- Red-tailed Hawk | Eastern Cottontail | 1 | Direct
-- Red-tailed Hawk | Garter Snake | 1 | Direct
-- Red-tailed Hawk | Grass Seeds | 2 | Indirect
-- Red-tailed Hawk | Grasses | 2 | Indirect
-- Red-tailed Hawk | Grasshopper | 3 | Indirect
-- Red-tailed Hawk | Meadow Vole | 1 | Direct
-- Red-tailed Hawk | Minnow | 2 | Indirect
-- Red-tailed Hawk | Sedges | 2 | Indirect
-- Red-tailed Hawk | Slug | 2 | Indirect
-- Red-tailed Hawk | White-footed Mouse | 1 | Direct
-- White-footed Mouse | Acorns | 1 | Direct
-- White-footed Mouse | Beetle | 1 | Direct
-- White-footed Mouse | Berries | 1 | Direct
-- White-footed Mouse | Grass Seeds | 1 | Direct
-- Yellow Perch | Crayfish | 1 | Direct
-- Yellow Perch | Daphnia | 1 | Direct
-- Yellow Perch | Mayfly Nymph | 1 | Direct
-- Yellow Perch | Minnow | 1 | Direct

-- Exercise 03. For indirect paths starting at Largemouth Bass, show the first thing Largemouth
-- Bass eats on the path and the food it reaches at the end.
-- Return: Food, First link, Depth.
WITH RECURSIVE FoodChain AS (
    SELECT animal AS Hunter, eats AS Food, 1 AS Depth, eats AS FirstFood
    FROM animal_eats

    UNION ALL

    SELECT chain.Hunter, edge.eats, chain.Depth + 1, chain.FirstFood
    FROM FoodChain AS chain
    INNER JOIN animal_eats AS edge ON edge.animal = chain.Food
)
SELECT DISTINCT Food, FirstFood AS "First link", Depth
FROM FoodChain
WHERE Hunter = 'Largemouth Bass' AND Depth > 1
ORDER BY Depth, Food, "First link";
-- Expected result with the demo data (11 rows)
-- Food | First link | Depth
-- Beetle | American Bullfrog | 2
-- Crayfish | American Bullfrog | 2
-- Crayfish | Yellow Perch | 2
-- Daphnia | Bluegill | 2
-- Daphnia | Yellow Perch | 2
-- Dragonfly | American Bullfrog | 2
-- Grasshopper | American Bullfrog | 2
-- Mayfly Nymph | Bluegill | 2
-- Mayfly Nymph | Yellow Perch | 2
-- Midge Larva | Bluegill | 2
-- Minnow | Yellow Perch | 2

-- Exercise 04. Count the different animals each hunter can reach through at least one
-- intermediate animal. A target counts as an animal if it also appears as a hunter in the table.
-- Return: Animal, Indirect animal prey.
WITH RECURSIVE FoodChain AS (
    SELECT animal AS Hunter, eats AS Food, 1 AS Depth
    FROM animal_eats

    UNION ALL

    SELECT chain.Hunter, edge.eats, chain.Depth + 1
    FROM FoodChain AS chain
    INNER JOIN animal_eats AS edge ON edge.animal = chain.Food
)
SELECT chain.Hunter AS Animal, COUNT(DISTINCT chain.Food) AS "Indirect animal prey"
FROM FoodChain AS chain
INNER JOIN (SELECT DISTINCT animal FROM animal_eats) AS hunter ON hunter.animal = chain.Food
WHERE chain.Depth >= 2
GROUP BY chain.Hunter
ORDER BY Animal;
-- Expected result with the demo data (3 rows)
-- Animal | Indirect animal prey
-- Great Blue Heron | 1
-- Great Horned Owl | 1
-- Red-tailed Hawk | 1

-- Exercise 05. Show the fewest feeding links Garter Snake needs to reach each reachable target.
-- If Garter Snake can reach a target directly and indirectly, use the direct path.
-- Return: Food, Minimum depth.
WITH RECURSIVE FoodChain AS (
    SELECT animal AS Hunter, eats AS Food, 1 AS Depth
    FROM animal_eats

    UNION ALL

    SELECT chain.Hunter, edge.eats, chain.Depth + 1
    FROM FoodChain AS chain
    INNER JOIN animal_eats AS edge ON edge.animal = chain.Food
)
SELECT Food, MIN(Depth) AS "Minimum depth"
FROM FoodChain
WHERE Hunter = 'Garter Snake'
GROUP BY Food
ORDER BY "Minimum depth", Food;
-- Expected result with the demo data (8 rows)
-- Food | Minimum depth
-- American Bullfrog | 1
-- Earthworm | 1
-- Minnow | 1
-- Slug | 1
-- Beetle | 2
-- Crayfish | 2
-- Dragonfly | 2
-- Grasshopper | 2

