-- Animals | Advanced Recursion SQL Queries
-- Run Animals.sql first and run the entire exercise in one batch.

-- Connect to the Animals database before running this file.

-- Exercise 01. Detect a cycle in a food chain.
-- Begin a transaction. If Grasshopper does not already eat Garter Snake,
-- insert that fictional feeding relationship.
-- Start a recursive CTE at Garter Snake with depth zero. For each branch,
-- keep the path and the names already visited on that branch. When the
-- next food repeats a visited name, mark the new row as a cycle and stop
-- extending that branch. Return only the rows that close a cycle, ordered
-- by depth and path.
-- Roll back the transaction on success or error so the table is restored
-- to its state before the exercise. Propagate any execution error.

BEGIN;

LOCK TABLE animal_eats IN SHARE ROW EXCLUSIVE MODE;
INSERT INTO animal_eats (animal, eats)
SELECT 'Grasshopper', 'Garter Snake'
WHERE NOT EXISTS (
    SELECT 1 FROM animal_eats WHERE animal = 'Grasshopper' AND eats = 'Garter Snake'
);

WITH RECURSIVE FoodChain AS (
        SELECT animal AS Food, 0 AS Depth,
               CAST(animal AS text) AS FoodPath,
               CAST(CONCAT('|', animal, '|') AS text) AS Visited,
               0 AS IsCycle
        FROM (SELECT DISTINCT animal FROM animal_eats WHERE animal = 'Garter Snake') AS start

        UNION ALL

        SELECT edge.eats, chain.Depth + 1,
               CAST(CONCAT(chain.FoodPath, ' > ', edge.eats) AS text),
               CAST(CONCAT(chain.Visited, edge.eats, '|') AS text),
               CASE WHEN POSITION(CONCAT('|', edge.eats, '|') IN chain.Visited) > 0 THEN 1 ELSE 0 END
        FROM FoodChain AS chain
        INNER JOIN animal_eats AS edge ON edge.animal = chain.Food
        WHERE chain.IsCycle = 0
    )
    SELECT Depth, FoodPath AS "Food path", IsCycle AS "Cycle detected"
    FROM FoodChain
    WHERE IsCycle = 1
    ORDER BY Depth, "Food path";

    -- Restore the rows that were present before the exercise.

ROLLBACK;

-- Expected result with the demo data (1 row)
-- Depth | Food path | Cycle detected
-- 3 | Garter Snake > American Bullfrog > Grasshopper > Garter Snake | 1
