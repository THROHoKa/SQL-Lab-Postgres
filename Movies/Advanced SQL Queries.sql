-- Worked solutions. Select the Movies demo database and run Movies.sql.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Movies database before running this file.

-- Movies | Advanced SQL Queries
-- These joins use different aliases of the movie-property table.

-- One table with one grouping column

-- Exercise 01. Count the distinct movies associated with each property.
-- Return: Property, Movies.
SELECT property AS Property, COUNT(DISTINCT movie) AS Movies
FROM movies
GROUP BY property
ORDER BY Movies DESC, property;
-- Expected result with the demo data (28 rows)
-- Property | Movies
-- Drama | 28
-- Action | 25
-- Adventure | 19
-- Biography | 11
-- Crime | 10
-- Comedy | 8
-- Animation | 7
-- Sci-Fi | 7
-- Fantasy | 4
-- History | 4
-- Superhero | 4
-- Thriller | 4
-- Anime | 3
-- Documentary | 3
-- Mystery | 3
-- Trash | 3
-- Family | 2
-- Horror | 2
-- Romance | 2
-- War | 2
-- Aviation | 1
-- Christmas | 1
-- Coming of Age | 1
-- Human Rights | 1
-- Musical | 1
-- Mythology | 1
-- Slice of Life | 1
-- Splatter | 1

-- Exercise 02. Count how many properties are recorded for each movie.
-- Return: Movie, Properties.
SELECT movie AS Movie, COUNT(property) AS Properties
FROM movies
GROUP BY movie
ORDER BY Properties DESC, movie;
-- Expected result with the demo data (54 rows)
-- Movie | Properties
-- Guardians of the Galaxy Vol. 3 | 5
-- Chainsaw Man - The Movie: Reze Arc | 4
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | 4
-- Dune: Part Two | 4
-- Everything Everywhere All at Once | 4
-- Jujutsu Kaisen 0 | 4
-- Spider-Man: No Way Home | 4
-- The Batman | 4
-- The Odyssey | 4
-- The Wild Robot | 4
-- You Can See Everything | 4
-- Dhurandhar | 3
-- Dhurandhar: The Revenge | 3
-- Drishyam 2 | 3
-- Flow | 3
-- Gangubai Kathiawadi | 3
-- Hamnet | 3
-- How to Train Your Dragon | 3
-- I'm Still Here | 3
-- K.G.F: Chapter 2 | 3
-- Kantara | 3
-- Kantara: A Legend - Chapter 1 | 3
-- Karthikeya 2 | 3
-- Maharaja | 3
-- Obsession | 3
-- Oppenheimer | 3
-- Poor Things | 3
-- Project Hail Mary | 3
-- Punjab '95 | 3
-- Puss in Boots: The Last Wish | 3
-- RRR | 3
-- Sita Ramam | 3
-- Society of the Snow | 3
-- Spider-Man: Across the Spider-Verse | 3
-- Spider-Man: Brand New Day | 3
-- They Live | 3
-- Thirteen Lives | 3
-- Top Gun: Maverick | 3
-- Vikram | 3
-- 12th Fail | 2
-- 20 Days in Mariupol | 2
-- All Quiet on the Western Front | 2
-- Close | 2
-- Dead Snow | 2
-- Die Hard | 2
-- I Swear | 2
-- Kin-dza-dza! | 2
-- Lost Ladies | 2
-- No Other Land | 2
-- Past Lives | 2
-- Perfect Days | 2
-- Rocketry: The Nambi Effect | 2
-- The Holdovers | 2
-- The Kashmir Files | 2

-- Aggregation after a join

-- Which other properties do Action movies have?
-- Exercise 03. Find which other properties occur on Action movies and count the distinct Action
-- movies associated with each other property.
-- Return: Other property, Action movies.
SELECT matched_property.property AS "Other property",
       COUNT(DISTINCT action_movie.movie) AS "Action movies"
FROM movies AS action_movie
INNER JOIN movies AS matched_property ON matched_property.movie = action_movie.movie
                                 AND matched_property.property <> action_movie.property
WHERE action_movie.property = 'Action'
GROUP BY matched_property.property
ORDER BY "Action movies" DESC, matched_property.property;
-- Expected result with the demo data (15 rows)
-- Other property | Action movies
-- Adventure | 15
-- Drama | 9
-- Crime | 6
-- Animation | 5
-- Superhero | 4
-- Anime | 3
-- Comedy | 3
-- Fantasy | 3
-- Sci-Fi | 3
-- Mystery | 2
-- Thriller | 2
-- Aviation | 1
-- Christmas | 1
-- Musical | 1
-- Mythology | 1

-- Which other movies share properties with They Live?
-- Exercise 04. Find movies sharing at least one property with They Live. Count how many distinct
-- properties each other movie shares with it.
-- Return: Movie, Shared properties.
SELECT other_movie.movie AS Movie, COUNT(DISTINCT other_movie.property) AS "Shared properties"
FROM movies AS reference_movie
INNER JOIN movies AS other_movie ON other_movie.property = reference_movie.property
                            AND other_movie.movie <> reference_movie.movie
WHERE reference_movie.movie = 'They Live'
GROUP BY other_movie.movie
ORDER BY "Shared properties" DESC, other_movie.movie;
-- Expected result with the demo data (8 rows)
-- Movie | Shared properties
-- Kin-dza-dza! | 2
-- Dead Snow | 1
-- Dune: Part Two | 1
-- Everything Everywhere All at Once | 1
-- Guardians of the Galaxy Vol. 3 | 1
-- Obsession | 1
-- Project Hail Mary | 1
-- The Wild Robot | 1

-- Nested aggregation: count properties per movie first, then take the average.
-- Exercise 05. Count properties per movie, then calculate the average number of properties per
-- movie.
-- Return: Properties per movie.
WITH RECURSIVE PropertiesPerMovie AS (
    SELECT movie, COUNT(property) AS TotalCount
    FROM movies
    GROUP BY movie
)
SELECT CAST(AVG(CAST(TotalCount AS decimal(12, 2))) AS decimal(12, 2)) AS "Properties per movie"
FROM PropertiesPerMovie;
-- Expected result with the demo data (1 row)
-- Properties per movie
-- 2.94

-- Count movies per property first, then calculate the average category size.
-- Exercise 06. Count distinct movies per property, then calculate the average size of a property
-- category.
-- Return: Movies per property.
WITH RECURSIVE MoviesPerProperty AS (
    SELECT property, COUNT(DISTINCT movie) AS TotalCount
    FROM movies
    GROUP BY property
)
SELECT CAST(AVG(CAST(TotalCount AS decimal(12, 2))) AS decimal(12, 2)) AS "Movies per property"
FROM MoviesPerProperty;
-- Expected result with the demo data (1 row)
-- Movies per property
-- 5.68

-- LEFT JOIN: show all movies and display Horror only when that property is present.
-- Exercise 07. List every distinct movie and show its Horror property if present. Keep the movie
-- in the result if the property is missing.
-- Return: Movie, Horror property.
WITH RECURSIVE MovieList AS (
    SELECT DISTINCT movie FROM movies
)
SELECT f.movie AS Movie, h.property AS "Horror property"
FROM MovieList AS f
LEFT JOIN movies AS h ON h.movie = f.movie AND h.property = 'Horror'
ORDER BY f.movie;
-- Expected result with the demo data (54 rows)
-- Movie | Horror property
-- 12th Fail | NULL
-- 20 Days in Mariupol | NULL
-- All Quiet on the Western Front | NULL
-- Chainsaw Man - The Movie: Reze Arc | NULL
-- Close | NULL
-- Dead Snow | NULL
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | NULL
-- Dhurandhar | NULL
-- Dhurandhar: The Revenge | NULL
-- Die Hard | NULL
-- Drishyam 2 | NULL
-- Dune: Part Two | NULL
-- Everything Everywhere All at Once | NULL
-- Flow | NULL
-- Gangubai Kathiawadi | NULL
-- Guardians of the Galaxy Vol. 3 | NULL
-- Hamnet | NULL
-- How to Train Your Dragon | NULL
-- I Swear | NULL
-- I'm Still Here | NULL
-- Jujutsu Kaisen 0 | NULL
-- K.G.F: Chapter 2 | NULL
-- Kantara | NULL
-- Kantara: A Legend - Chapter 1 | NULL
-- Karthikeya 2 | NULL
-- Kin-dza-dza! | NULL
-- Lost Ladies | NULL
-- Maharaja | NULL
-- No Other Land | NULL
-- Obsession | Horror
-- Oppenheimer | NULL
-- Past Lives | NULL
-- Perfect Days | NULL
-- Poor Things | NULL
-- Project Hail Mary | NULL
-- Punjab '95 | NULL
-- Puss in Boots: The Last Wish | NULL
-- RRR | NULL
-- Rocketry: The Nambi Effect | NULL
-- Sita Ramam | NULL
-- Society of the Snow | NULL
-- Spider-Man: Across the Spider-Verse | NULL
-- Spider-Man: Brand New Day | NULL
-- Spider-Man: No Way Home | NULL
-- The Batman | NULL
-- The Holdovers | NULL
-- The Kashmir Files | NULL
-- The Odyssey | NULL
-- The Wild Robot | NULL
-- They Live | Horror
-- Thirteen Lives | NULL
-- Top Gun: Maverick | NULL
-- Vikram | NULL
-- You Can See Everything | NULL

-- Require Action and look for Christmas as an optional match. Die Hard matches both.
-- Exercise 08. List every Action movie. Show the Christmas property if present or 'No Christmas
-- tag' otherwise.
-- Return: Action movie, Christmas property.
SELECT a.movie AS "Action movie", COALESCE(c.property, 'No Christmas tag') AS "Christmas property"
FROM movies AS a
LEFT JOIN movies AS c ON c.movie = a.movie AND c.property = 'Christmas'
WHERE a.property = 'Action'
ORDER BY a.movie;
-- Expected result with the demo data (25 rows)
-- Action movie | Christmas property
-- Chainsaw Man - The Movie: Reze Arc | No Christmas tag
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | No Christmas tag
-- Dhurandhar | No Christmas tag
-- Dhurandhar: The Revenge | No Christmas tag
-- Die Hard | Christmas
-- Dune: Part Two | No Christmas tag
-- Everything Everywhere All at Once | No Christmas tag
-- Guardians of the Galaxy Vol. 3 | No Christmas tag
-- How to Train Your Dragon | No Christmas tag
-- Jujutsu Kaisen 0 | No Christmas tag
-- K.G.F: Chapter 2 | No Christmas tag
-- Kantara | No Christmas tag
-- Kantara: A Legend - Chapter 1 | No Christmas tag
-- Karthikeya 2 | No Christmas tag
-- Maharaja | No Christmas tag
-- Puss in Boots: The Last Wish | No Christmas tag
-- RRR | No Christmas tag
-- Sita Ramam | No Christmas tag
-- Spider-Man: Across the Spider-Verse | No Christmas tag
-- Spider-Man: Brand New Day | No Christmas tag
-- Spider-Man: No Way Home | No Christmas tag
-- The Batman | No Christmas tag
-- The Odyssey | No Christmas tag
-- Top Gun: Maverick | No Christmas tag
-- Vikram | No Christmas tag

-- LEFT JOIN with no match: find Sci-Fi movies with no Adventure tag.
-- Exercise 09. Use a LEFT JOIN to find Sci-Fi movies with no Adventure tag.
-- Return: Sci-Fi movie.
SELECT s.movie AS "Sci-Fi movie"
FROM movies AS s
LEFT JOIN movies AS a ON a.movie = s.movie AND a.property = 'Adventure'
WHERE s.property = 'Sci-Fi' AND a.movie IS NULL
ORDER BY s.movie;
-- Expected result with the demo data (2 rows)
-- Sci-Fi movie
-- Kin-dza-dza!
-- They Live

