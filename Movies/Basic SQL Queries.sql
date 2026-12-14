-- Worked solutions. Select the Movies demo database and run Movies.sql.
-- Expected output lists every row. NULL marks a missing value.
-- Row order may vary with database collation and where sort values tie.

-- Connect to the Movies database before running this file.

-- Movies | Basic SQL Queries
-- The schema has one table with one row per movie-property pair.

-- One-table queries

-- Exercise 01. List each distinct movie once and show how many characters are in its title. Sort
-- longest titles first.
-- Return: Movie, Title length.
SELECT DISTINCT movie AS Movie, LENGTH(movie) AS "Title length"
FROM movies
ORDER BY "Title length" DESC, movie;
-- Expected result with the demo data (54 rows)
-- Movie | Title length
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | 46
-- Spider-Man: Across the Spider-Verse | 35
-- Chainsaw Man - The Movie: Reze Arc | 34
-- Everything Everywhere All at Once | 33
-- All Quiet on the Western Front | 30
-- Guardians of the Galaxy Vol. 3 | 30
-- Kantara: A Legend - Chapter 1 | 29
-- Puss in Boots: The Last Wish | 28
-- Rocketry: The Nambi Effect | 26
-- Spider-Man: Brand New Day | 25
-- How to Train Your Dragon | 24
-- Dhurandhar: The Revenge | 23
-- Spider-Man: No Way Home | 23
-- You Can See Everything | 22
-- 20 Days in Mariupol | 19
-- Gangubai Kathiawadi | 19
-- Society of the Snow | 19
-- Project Hail Mary | 17
-- The Kashmir Files | 17
-- Top Gun: Maverick | 17
-- Jujutsu Kaisen 0 | 16
-- K.G.F: Chapter 2 | 16
-- Dune: Part Two | 14
-- I'm Still Here | 14
-- The Wild Robot | 14
-- Thirteen Lives | 14
-- No Other Land | 13
-- The Holdovers | 13
-- Karthikeya 2 | 12
-- Kin-dza-dza! | 12
-- Perfect Days | 12
-- Lost Ladies | 11
-- Oppenheimer | 11
-- Poor Things | 11
-- The Odyssey | 11
-- Dhurandhar | 10
-- Drishyam 2 | 10
-- Past Lives | 10
-- Punjab '95 | 10
-- Sita Ramam | 10
-- The Batman | 10
-- 12th Fail | 9
-- Dead Snow | 9
-- Obsession | 9
-- They Live | 9
-- Die Hard | 8
-- Maharaja | 8
-- I Swear | 7
-- Kantara | 7
-- Hamnet | 6
-- Vikram | 6
-- Close | 5
-- Flow | 4
-- RRR | 3

-- Exercise 02. Build a display label in the form 'Movie (Property)' for each Sci-Fi, Splatter, or
-- Trash entry.
-- Return: Movie, Display label.
SELECT movie AS Movie, CONCAT(movie, ' (', property, ')') AS "Display label"
FROM movies
WHERE property IN ('Sci-Fi', 'Splatter', 'Trash')
ORDER BY property, movie;
-- Expected result with the demo data (11 rows)
-- Movie | Display label
-- Dune: Part Two | Dune: Part Two (Sci-Fi)
-- Everything Everywhere All at Once | Everything Everywhere All at Once (Sci-Fi)
-- Guardians of the Galaxy Vol. 3 | Guardians of the Galaxy Vol. 3 (Sci-Fi)
-- Kin-dza-dza! | Kin-dza-dza! (Sci-Fi)
-- Project Hail Mary | Project Hail Mary (Sci-Fi)
-- The Wild Robot | The Wild Robot (Sci-Fi)
-- They Live | They Live (Sci-Fi)
-- Dead Snow | Dead Snow (Splatter)
-- Dead Snow | Dead Snow (Trash)
-- Kin-dza-dza! | Kin-dza-dza! (Trash)
-- They Live | They Live (Trash)

-- Exercise 03. Label each movie-property row 'Lecture example property' when the property is
-- Christmas, Trash, or Splatter, and 'Other property' otherwise.
-- Return: Movie, Property, Group.
SELECT movie AS Movie, property AS Property,
       CASE WHEN property IN ('Christmas', 'Trash', 'Splatter')
            THEN 'Lecture example property' ELSE 'Other property' END AS Group
FROM movies
ORDER BY movie, property;
-- Expected result with the demo data (159 rows)
-- Movie | Property | Group
-- 12th Fail | Biography | Other property
-- 12th Fail | Drama | Other property
-- 20 Days in Mariupol | Documentary | Other property
-- 20 Days in Mariupol | War | Other property
-- All Quiet on the Western Front | Drama | Other property
-- All Quiet on the Western Front | War | Other property
-- Chainsaw Man - The Movie: Reze Arc | Action | Other property
-- Chainsaw Man - The Movie: Reze Arc | Adventure | Other property
-- Chainsaw Man - The Movie: Reze Arc | Animation | Other property
-- Chainsaw Man - The Movie: Reze Arc | Anime | Other property
-- Close | Coming of Age | Other property
-- Close | Drama | Other property
-- Dead Snow | Splatter | Lecture example property
-- Dead Snow | Trash | Lecture example property
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Action | Other property
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Adventure | Other property
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Animation | Other property
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Anime | Other property
-- Dhurandhar | Action | Other property
-- Dhurandhar | Crime | Other property
-- Dhurandhar | Thriller | Other property
-- Dhurandhar: The Revenge | Action | Other property
-- Dhurandhar: The Revenge | Crime | Other property
-- Dhurandhar: The Revenge | Thriller | Other property
-- Die Hard | Action | Other property
-- Die Hard | Christmas | Lecture example property
-- Drishyam 2 | Crime | Other property
-- Drishyam 2 | Drama | Other property
-- Drishyam 2 | Mystery | Other property
-- Dune: Part Two | Action | Other property
-- Dune: Part Two | Adventure | Other property
-- Dune: Part Two | Drama | Other property
-- Dune: Part Two | Sci-Fi | Other property
-- Everything Everywhere All at Once | Action | Other property
-- Everything Everywhere All at Once | Adventure | Other property
-- Everything Everywhere All at Once | Comedy | Other property
-- Everything Everywhere All at Once | Sci-Fi | Other property
-- Flow | Adventure | Other property
-- Flow | Animation | Other property
-- Flow | Family | Other property
-- Gangubai Kathiawadi | Biography | Other property
-- Gangubai Kathiawadi | Crime | Other property
-- Gangubai Kathiawadi | Drama | Other property
-- Guardians of the Galaxy Vol. 3 | Action | Other property
-- Guardians of the Galaxy Vol. 3 | Adventure | Other property
-- Guardians of the Galaxy Vol. 3 | Comedy | Other property
-- Guardians of the Galaxy Vol. 3 | Sci-Fi | Other property
-- Guardians of the Galaxy Vol. 3 | Superhero | Other property
-- Hamnet | Biography | Other property
-- Hamnet | Drama | Other property
-- Hamnet | History | Other property
-- How to Train Your Dragon | Action | Other property
-- How to Train Your Dragon | Adventure | Other property
-- How to Train Your Dragon | Comedy | Other property
-- I Swear | Biography | Other property
-- I Swear | Drama | Other property
-- I'm Still Here | Biography | Other property
-- I'm Still Here | Drama | Other property
-- I'm Still Here | History | Other property
-- Jujutsu Kaisen 0 | Action | Other property
-- Jujutsu Kaisen 0 | Animation | Other property
-- Jujutsu Kaisen 0 | Anime | Other property
-- Jujutsu Kaisen 0 | Fantasy | Other property
-- K.G.F: Chapter 2 | Action | Other property
-- K.G.F: Chapter 2 | Crime | Other property
-- K.G.F: Chapter 2 | Drama | Other property
-- Kantara | Action | Other property
-- Kantara | Adventure | Other property
-- Kantara | Drama | Other property
-- Kantara: A Legend - Chapter 1 | Action | Other property
-- Kantara: A Legend - Chapter 1 | Adventure | Other property
-- Kantara: A Legend - Chapter 1 | Drama | Other property
-- Karthikeya 2 | Action | Other property
-- Karthikeya 2 | Adventure | Other property
-- Karthikeya 2 | Fantasy | Other property
-- Kin-dza-dza! | Sci-Fi | Other property
-- Kin-dza-dza! | Trash | Lecture example property
-- Lost Ladies | Comedy | Other property
-- Lost Ladies | Drama | Other property
-- Maharaja | Action | Other property
-- Maharaja | Crime | Other property
-- Maharaja | Drama | Other property
-- No Other Land | Documentary | Other property
-- No Other Land | Human Rights | Other property
-- Obsession | Fantasy | Other property
-- Obsession | Horror | Other property
-- Obsession | Thriller | Other property
-- Oppenheimer | Biography | Other property
-- Oppenheimer | Drama | Other property
-- Oppenheimer | History | Other property
-- Past Lives | Drama | Other property
-- Past Lives | Romance | Other property
-- Perfect Days | Drama | Other property
-- Perfect Days | Slice of Life | Other property
-- Poor Things | Comedy | Other property
-- Poor Things | Drama | Other property
-- Poor Things | Romance | Other property
-- Project Hail Mary | Adventure | Other property
-- Project Hail Mary | Comedy | Other property
-- Project Hail Mary | Sci-Fi | Other property
-- Punjab '95 | Biography | Other property
-- Punjab '95 | Crime | Other property
-- Punjab '95 | Drama | Other property
-- Puss in Boots: The Last Wish | Action | Other property
-- Puss in Boots: The Last Wish | Adventure | Other property
-- Puss in Boots: The Last Wish | Animation | Other property
-- RRR | Action | Other property
-- RRR | Adventure | Other property
-- RRR | Drama | Other property
-- Rocketry: The Nambi Effect | Biography | Other property
-- Rocketry: The Nambi Effect | Drama | Other property
-- Sita Ramam | Action | Other property
-- Sita Ramam | Drama | Other property
-- Sita Ramam | Musical | Other property
-- Society of the Snow | Adventure | Other property
-- Society of the Snow | Biography | Other property
-- Society of the Snow | Drama | Other property
-- Spider-Man: Across the Spider-Verse | Action | Other property
-- Spider-Man: Across the Spider-Verse | Adventure | Other property
-- Spider-Man: Across the Spider-Verse | Animation | Other property
-- Spider-Man: Brand New Day | Action | Other property
-- Spider-Man: Brand New Day | Adventure | Other property
-- Spider-Man: Brand New Day | Superhero | Other property
-- Spider-Man: No Way Home | Action | Other property
-- Spider-Man: No Way Home | Adventure | Other property
-- Spider-Man: No Way Home | Fantasy | Other property
-- Spider-Man: No Way Home | Superhero | Other property
-- The Batman | Action | Other property
-- The Batman | Crime | Other property
-- The Batman | Mystery | Other property
-- The Batman | Superhero | Other property
-- The Holdovers | Comedy | Other property
-- The Holdovers | Drama | Other property
-- The Kashmir Files | Drama | Other property
-- The Kashmir Files | History | Other property
-- The Odyssey | Action | Other property
-- The Odyssey | Adventure | Other property
-- The Odyssey | Drama | Other property
-- The Odyssey | Mythology | Other property
-- The Wild Robot | Adventure | Other property
-- The Wild Robot | Animation | Other property
-- The Wild Robot | Family | Other property
-- The Wild Robot | Sci-Fi | Other property
-- They Live | Horror | Other property
-- They Live | Sci-Fi | Other property
-- They Live | Trash | Lecture example property
-- Thirteen Lives | Biography | Other property
-- Thirteen Lives | Drama | Other property
-- Thirteen Lives | Thriller | Other property
-- Top Gun: Maverick | Action | Other property
-- Top Gun: Maverick | Aviation | Other property
-- Top Gun: Maverick | Drama | Other property
-- Vikram | Action | Other property
-- Vikram | Crime | Other property
-- Vikram | Mystery | Other property
-- You Can See Everything | Biography | Other property
-- You Can See Everything | Comedy | Other property
-- You Can See Everything | Crime | Other property
-- You Can See Everything | Documentary | Other property

-- INNER JOIN with two sources

-- Match genres and themes to a small lookup table defined with VALUES.
-- Exercise 04. Join the movie-property table to an inline VALUES lookup. Map Sci-Fi to Science
-- Fiction, Christmas to Christmas Film, and Splatter to Splatter Film.
-- Return: Movie, Property, Description.
SELECT m.movie AS Movie, m.property AS Property, t.Description
FROM movies AS m
INNER JOIN (VALUES
    ('Sci-Fi', 'Science Fiction'),
    ('Christmas', 'Christmas Film'),
    ('Splatter', 'Splatter Film')
) AS t(Property, Description) ON t.Property = m.property
ORDER BY t.Description, m.movie;
-- Expected result with the demo data (9 rows)
-- Movie | Property | Description
-- Die Hard | Christmas | Christmas Film
-- Dune: Part Two | Sci-Fi | Science Fiction
-- Everything Everywhere All at Once | Sci-Fi | Science Fiction
-- Guardians of the Galaxy Vol. 3 | Sci-Fi | Science Fiction
-- Kin-dza-dza! | Sci-Fi | Science Fiction
-- Project Hail Mary | Sci-Fi | Science Fiction
-- The Wild Robot | Sci-Fi | Science Fiction
-- They Live | Sci-Fi | Science Fiction
-- Dead Snow | Splatter | Splatter Film

-- Each table alias looks for a different property of the same movie.
-- Exercise 05. Use two aliases of the movie table to find movies tagged both Action and Adventure.
-- Show both tag columns.
-- Return: Movie, Genre A, Genre B.
SELECT a.movie AS Movie, a.property AS "Genre A", b.property AS "Genre B"
FROM movies AS a
INNER JOIN movies AS b ON b.movie = a.movie
WHERE a.property = 'Action' AND b.property = 'Adventure'
ORDER BY a.movie;
-- Expected result with the demo data (15 rows)
-- Movie | Genre A | Genre B
-- Chainsaw Man - The Movie: Reze Arc | Action | Adventure
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Action | Adventure
-- Dune: Part Two | Action | Adventure
-- Everything Everywhere All at Once | Action | Adventure
-- Guardians of the Galaxy Vol. 3 | Action | Adventure
-- How to Train Your Dragon | Action | Adventure
-- Kantara | Action | Adventure
-- Kantara: A Legend - Chapter 1 | Action | Adventure
-- Karthikeya 2 | Action | Adventure
-- Puss in Boots: The Last Wish | Action | Adventure
-- RRR | Action | Adventure
-- Spider-Man: Across the Spider-Verse | Action | Adventure
-- Spider-Man: Brand New Day | Action | Adventure
-- Spider-Man: No Way Home | Action | Adventure
-- The Odyssey | Action | Adventure

-- INNER JOIN with three sources

-- Exercise 06. Use three aliases of the movie table to find movies tagged Action, Adventure, and
-- Sci-Fi. Show the title and all three tags.
-- Return: Movie, Genre A, Genre B, Genre C.
SELECT a.movie AS Movie, a.property AS "Genre A",
       b.property AS "Genre B", c.property AS "Genre C"
FROM movies AS a
INNER JOIN movies AS b ON b.movie = a.movie
INNER JOIN movies AS c ON c.movie = a.movie
WHERE a.property = 'Action' AND b.property = 'Adventure' AND c.property = 'Sci-Fi'
ORDER BY a.movie;
-- Expected result with the demo data (3 rows)
-- Movie | Genre A | Genre B | Genre C
-- Dune: Part Two | Action | Adventure | Sci-Fi
-- Everything Everywhere All at Once | Action | Adventure | Sci-Fi
-- Guardians of the Galaxy Vol. 3 | Action | Adventure | Sci-Fi

-- Exercise 07. Use three aliases of the movie table to find movies tagged Drama, Biography, and
-- History. Show the title and all three tags.
-- Return: Movie, Genre A, Genre B, Genre C.
SELECT a.movie AS Movie, a.property AS "Genre A",
       b.property AS "Genre B", c.property AS "Genre C"
FROM movies AS a
INNER JOIN movies AS b ON b.movie = a.movie
INNER JOIN movies AS c ON c.movie = a.movie
WHERE a.property = 'Drama' AND b.property = 'Biography' AND c.property = 'History'
ORDER BY a.movie;
-- Expected result with the demo data (3 rows)
-- Movie | Genre A | Genre B | Genre C
-- Hamnet | Drama | Biography | History
-- I'm Still Here | Drama | Biography | History
-- Oppenheimer | Drama | Biography | History

-- Self-join: list each pair of properties for a movie once.
-- Exercise 08. Use a self-join to list all distinct pairs of properties for each movie without
-- repeating a pair in reverse order.
-- Return: Movie, Property A, Property B.
SELECT a.movie AS Movie, a.property AS "Property A", b.property AS "Property B"
FROM movies AS a
INNER JOIN movies AS b ON b.movie = a.movie AND a.property < b.property
ORDER BY a.movie, a.property, b.property;
-- Expected result with the demo data (169 rows)
-- Movie | Property A | Property B
-- 12th Fail | Biography | Drama
-- 20 Days in Mariupol | Documentary | War
-- All Quiet on the Western Front | Drama | War
-- Chainsaw Man - The Movie: Reze Arc | Action | Adventure
-- Chainsaw Man - The Movie: Reze Arc | Action | Animation
-- Chainsaw Man - The Movie: Reze Arc | Action | Anime
-- Chainsaw Man - The Movie: Reze Arc | Adventure | Animation
-- Chainsaw Man - The Movie: Reze Arc | Adventure | Anime
-- Chainsaw Man - The Movie: Reze Arc | Animation | Anime
-- Close | Coming of Age | Drama
-- Dead Snow | Splatter | Trash
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Action | Adventure
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Action | Animation
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Action | Anime
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Adventure | Animation
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Adventure | Anime
-- Demon Slayer: Kimetsu No Yaiba Infinity Castle | Animation | Anime
-- Dhurandhar | Action | Crime
-- Dhurandhar | Action | Thriller
-- Dhurandhar | Crime | Thriller
-- Dhurandhar: The Revenge | Action | Crime
-- Dhurandhar: The Revenge | Action | Thriller
-- Dhurandhar: The Revenge | Crime | Thriller
-- Die Hard | Action | Christmas
-- Drishyam 2 | Crime | Drama
-- Drishyam 2 | Crime | Mystery
-- Drishyam 2 | Drama | Mystery
-- Dune: Part Two | Action | Adventure
-- Dune: Part Two | Action | Drama
-- Dune: Part Two | Action | Sci-Fi
-- Dune: Part Two | Adventure | Drama
-- Dune: Part Two | Adventure | Sci-Fi
-- Dune: Part Two | Drama | Sci-Fi
-- Everything Everywhere All at Once | Action | Adventure
-- Everything Everywhere All at Once | Action | Comedy
-- Everything Everywhere All at Once | Action | Sci-Fi
-- Everything Everywhere All at Once | Adventure | Comedy
-- Everything Everywhere All at Once | Adventure | Sci-Fi
-- Everything Everywhere All at Once | Comedy | Sci-Fi
-- Flow | Adventure | Animation
-- Flow | Adventure | Family
-- Flow | Animation | Family
-- Gangubai Kathiawadi | Biography | Crime
-- Gangubai Kathiawadi | Biography | Drama
-- Gangubai Kathiawadi | Crime | Drama
-- Guardians of the Galaxy Vol. 3 | Action | Adventure
-- Guardians of the Galaxy Vol. 3 | Action | Comedy
-- Guardians of the Galaxy Vol. 3 | Action | Sci-Fi
-- Guardians of the Galaxy Vol. 3 | Action | Superhero
-- Guardians of the Galaxy Vol. 3 | Adventure | Comedy
-- Guardians of the Galaxy Vol. 3 | Adventure | Sci-Fi
-- Guardians of the Galaxy Vol. 3 | Adventure | Superhero
-- Guardians of the Galaxy Vol. 3 | Comedy | Sci-Fi
-- Guardians of the Galaxy Vol. 3 | Comedy | Superhero
-- Guardians of the Galaxy Vol. 3 | Sci-Fi | Superhero
-- Hamnet | Biography | Drama
-- Hamnet | Biography | History
-- Hamnet | Drama | History
-- How to Train Your Dragon | Action | Adventure
-- How to Train Your Dragon | Action | Comedy
-- How to Train Your Dragon | Adventure | Comedy
-- I Swear | Biography | Drama
-- I'm Still Here | Biography | Drama
-- I'm Still Here | Biography | History
-- I'm Still Here | Drama | History
-- Jujutsu Kaisen 0 | Action | Animation
-- Jujutsu Kaisen 0 | Action | Anime
-- Jujutsu Kaisen 0 | Action | Fantasy
-- Jujutsu Kaisen 0 | Animation | Anime
-- Jujutsu Kaisen 0 | Animation | Fantasy
-- Jujutsu Kaisen 0 | Anime | Fantasy
-- K.G.F: Chapter 2 | Action | Crime
-- K.G.F: Chapter 2 | Action | Drama
-- K.G.F: Chapter 2 | Crime | Drama
-- Kantara | Action | Adventure
-- Kantara | Action | Drama
-- Kantara | Adventure | Drama
-- Kantara: A Legend - Chapter 1 | Action | Adventure
-- Kantara: A Legend - Chapter 1 | Action | Drama
-- Kantara: A Legend - Chapter 1 | Adventure | Drama
-- Karthikeya 2 | Action | Adventure
-- Karthikeya 2 | Action | Fantasy
-- Karthikeya 2 | Adventure | Fantasy
-- Kin-dza-dza! | Sci-Fi | Trash
-- Lost Ladies | Comedy | Drama
-- Maharaja | Action | Crime
-- Maharaja | Action | Drama
-- Maharaja | Crime | Drama
-- No Other Land | Documentary | Human Rights
-- Obsession | Fantasy | Horror
-- Obsession | Fantasy | Thriller
-- Obsession | Horror | Thriller
-- Oppenheimer | Biography | Drama
-- Oppenheimer | Biography | History
-- Oppenheimer | Drama | History
-- Past Lives | Drama | Romance
-- Perfect Days | Drama | Slice of Life
-- Poor Things | Comedy | Drama
-- Poor Things | Comedy | Romance
-- Poor Things | Drama | Romance
-- Project Hail Mary | Adventure | Comedy
-- Project Hail Mary | Adventure | Sci-Fi
-- Project Hail Mary | Comedy | Sci-Fi
-- Punjab '95 | Biography | Crime
-- Punjab '95 | Biography | Drama
-- Punjab '95 | Crime | Drama
-- Puss in Boots: The Last Wish | Action | Adventure
-- Puss in Boots: The Last Wish | Action | Animation
-- Puss in Boots: The Last Wish | Adventure | Animation
-- RRR | Action | Adventure
-- RRR | Action | Drama
-- RRR | Adventure | Drama
-- Rocketry: The Nambi Effect | Biography | Drama
-- Sita Ramam | Action | Drama
-- Sita Ramam | Action | Musical
-- Sita Ramam | Drama | Musical
-- Society of the Snow | Adventure | Biography
-- Society of the Snow | Adventure | Drama
-- Society of the Snow | Biography | Drama
-- Spider-Man: Across the Spider-Verse | Action | Adventure
-- Spider-Man: Across the Spider-Verse | Action | Animation
-- Spider-Man: Across the Spider-Verse | Adventure | Animation
-- Spider-Man: Brand New Day | Action | Adventure
-- Spider-Man: Brand New Day | Action | Superhero
-- Spider-Man: Brand New Day | Adventure | Superhero
-- Spider-Man: No Way Home | Action | Adventure
-- Spider-Man: No Way Home | Action | Fantasy
-- Spider-Man: No Way Home | Action | Superhero
-- Spider-Man: No Way Home | Adventure | Fantasy
-- Spider-Man: No Way Home | Adventure | Superhero
-- Spider-Man: No Way Home | Fantasy | Superhero
-- The Batman | Action | Crime
-- The Batman | Action | Mystery
-- The Batman | Action | Superhero
-- The Batman | Crime | Mystery
-- The Batman | Crime | Superhero
-- The Batman | Mystery | Superhero
-- The Holdovers | Comedy | Drama
-- The Kashmir Files | Drama | History
-- The Odyssey | Action | Adventure
-- The Odyssey | Action | Drama
-- The Odyssey | Action | Mythology
-- The Odyssey | Adventure | Drama
-- The Odyssey | Adventure | Mythology
-- The Odyssey | Drama | Mythology
-- The Wild Robot | Adventure | Animation
-- The Wild Robot | Adventure | Family
-- The Wild Robot | Adventure | Sci-Fi
-- The Wild Robot | Animation | Family
-- The Wild Robot | Animation | Sci-Fi
-- The Wild Robot | Family | Sci-Fi
-- They Live | Horror | Sci-Fi
-- They Live | Horror | Trash
-- They Live | Sci-Fi | Trash
-- Thirteen Lives | Biography | Drama
-- Thirteen Lives | Biography | Thriller
-- Thirteen Lives | Drama | Thriller
-- Top Gun: Maverick | Action | Aviation
-- Top Gun: Maverick | Action | Drama
-- Top Gun: Maverick | Aviation | Drama
-- Vikram | Action | Crime
-- Vikram | Action | Mystery
-- Vikram | Crime | Mystery
-- You Can See Everything | Biography | Comedy
-- You Can See Everything | Biography | Crime
-- You Can See Everything | Biography | Documentary
-- You Can See Everything | Comedy | Crime
-- You Can See Everything | Comedy | Documentary
-- You Can See Everything | Crime | Documentary

