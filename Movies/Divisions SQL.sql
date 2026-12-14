-- Worked solutions. Select the Movies demo database and run Movies.sql.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Movies database before running this file.

-- Movies | Relational Division
-- Which movies have ALL three required properties?
-- The table uses 'Action' as the property for action movies.
-- No movie in the demo data has Splatter, Sci-Fi, and Action together.

-- Exercise 01. Use relational division with two EXCEPT operations to find movies tagged Splatter,
-- Sci-Fi, and Action. Give the three strings in a VALUES expression in the FROM clause.
-- Return: movie.
WITH MovieList AS (
    SELECT DISTINCT movie FROM movies
),
MissingProperties AS (
    SELECT f.movie, g.Property
    FROM MovieList AS f
    CROSS JOIN (VALUES ('Splatter'), ('Sci-Fi'), ('Action')) AS g(Property)

    EXCEPT

    SELECT movie, property FROM movies
)
SELECT movie FROM MovieList

EXCEPT

SELECT movie FROM MissingProperties
ORDER BY movie;
-- Expected result with the demo data (0 rows)
-- movie
-- No rows.

-- The same pattern with a combination that matches some of the demo data.
-- Exercise 02. Repeat the relational division for Action, Adventure, and Sci-Fi. Use a VALUES
-- expression and two EXCEPT operations.
-- Return: movie.
WITH MovieList AS (
    SELECT DISTINCT movie FROM movies
),
MissingProperties AS (
    SELECT f.movie, g.Property
    FROM MovieList AS f
    CROSS JOIN (VALUES ('Action'), ('Adventure'), ('Sci-Fi')) AS g(Property)

    EXCEPT

    SELECT movie, property FROM movies
)
SELECT movie FROM MovieList

EXCEPT

SELECT movie FROM MissingProperties
ORDER BY movie;
-- Expected result with the demo data (3 rows)
-- movie
-- Dune: Part Two
-- Everything Everywhere All at Once
-- Guardians of the Galaxy Vol. 3

