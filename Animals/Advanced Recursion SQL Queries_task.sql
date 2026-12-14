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

-- Write your SQL here.

-- Expected result with the demo data (1 row)
-- Depth | Food path | Cycle detected
-- 3 | Garter Snake > American Bullfrog > Grasshopper > Garter Snake | 1
