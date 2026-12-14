-- Worked solutions. Run BikeStore.sql and select the BikeStore database.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the BikeStore database before running this file.

-- BikeStores | Relational Division
-- Which stores have at least one bike in stock in EVERY requested category?

-- Exercise 01. Use relational division with two EXCEPT operations to find stores with stock in all
-- three categories: Mountain Bikes, Road Bikes, and Cruisers Bicycles. Count a category only if at
-- least one product in it has positive stock.
-- Return: Store.
WITH RequiredCategories AS (
    SELECT v.Category
    FROM (VALUES ('Mountain Bikes'), ('Road Bikes'), ('Cruisers Bicycles')) AS v(Category)
),
MissingCategories AS (
    -- All required store-category pairs minus the pairs that are actually in stock.
    SELECT s.store_id, g.Category
    FROM stores AS s
    CROSS JOIN RequiredCategories AS g

    EXCEPT

    SELECT l.store_id, c.category_name
    FROM stocks AS l
    INNER JOIN products AS p ON p.product_id = l.product_id
    INNER JOIN categories AS c ON c.category_id = p.category_id
    WHERE l.quantity > 0
),
MatchingStores AS (
    -- All stores minus those missing at least one required category.
    SELECT store_id FROM stores

    EXCEPT

    SELECT store_id FROM MissingCategories
)
SELECT s.store_name AS Store
FROM MatchingStores AS p
INNER JOIN stores AS s ON s.store_id = p.store_id
ORDER BY s.store_name;
-- Expected result with the demo data (3 rows)
-- Store
-- Baldwin Bikes
-- Rowlett Bikes
-- Santa Cruz Bikes

