-- Simple example Division with movies
-- PostgreSQL: rebuild the table in the current database.
-- Source: IMDb Non-Commercial Datasets, snapshot 2026-12-11.
-- https://developer.imdb.com/non-commercial-datasets/
-- Feature films first released 2021-12-11 through 2026-12-11.
-- At least 50,000 votes. Ordered by rating, then by number of votes.
-- Properties include IMDb genres and selected thematic labels.

BEGIN;

DROP TABLE IF EXISTS movies;
CREATE TABLE movies (
    movie varchar(200),
    property varchar(30)
);

-- Original lecture examples
INSERT INTO movies (movie, property) VALUES
    ('Die Hard',	'Action'),
    ('Die Hard',	'Christmas'),
    ('They Live',	'Sci-Fi'),
    ('They Live',	'Trash'),
    ('They Live',	'Horror'),
    ('Kin-dza-dza!','Sci-Fi'),
    ('Kin-dza-dza!','Trash'),
    ('Dead Snow',	'Trash'),
    ('Dead Snow',	'Splatter');

INSERT INTO movies (movie, property) VALUES
-- 1. tt28089784 (2026, IMDb 8.7)
    ('Punjab ''95', 'Biography'),
    ('Punjab ''95', 'Crime'),
    ('Punjab ''95', 'Drama'),
-- 2. tt45368240 (2026, IMDb 8.7)
    ('You Can See Everything', 'Biography'),
    ('You Can See Everything', 'Comedy'),
    ('You Can See Everything', 'Crime'),
    ('You Can See Everything', 'Documentary'),
-- 3. tt23849204 (2023, IMDb 8.6)
    ('12th Fail', 'Biography'),
    ('12th Fail', 'Drama'),
-- 4. tt9263550 (2022, IMDb 8.6)
    ('Rocketry: The Nambi Effect', 'Biography'),
    ('Rocketry: The Nambi Effect', 'Drama'),
-- 5. tt9362722 (2023, IMDb 8.5)
    ('Spider-Man: Across the Spider-Verse', 'Action'),
    ('Spider-Man: Across the Spider-Verse', 'Adventure'),
    ('Spider-Man: Across the Spider-Verse', 'Animation'),
-- 6. tt20850406 (2022, IMDb 8.5)
    ('Sita Ramam', 'Action'),
    ('Sita Ramam', 'Drama'),
    ('Sita Ramam', 'Musical'),
-- 7. tt24082438 (2023, IMDb 8.5)
    ('20 Days in Mariupol', 'Documentary'),
    ('20 Days in Mariupol', 'War'),
-- 8. tt15239678 (2024, IMDb 8.4)
    ('Dune: Part Two', 'Action'),
    ('Dune: Part Two', 'Adventure'),
    ('Dune: Part Two', 'Drama'),
    ('Dune: Part Two', 'Sci-Fi'),
-- 9. tt10811166 (2022, IMDb 8.4)
    ('The Kashmir Files', 'Drama'),
    ('The Kashmir Files', 'History'),
-- 10. tt33764258 (2026, IMDb 8.3)
    ('The Odyssey', 'Action'),
    ('The Odyssey', 'Adventure'),
    ('The Odyssey', 'Drama'),
    ('The Odyssey', 'Mythology'),
-- 11. tt9179430 (2022, IMDb 8.3)
    ('Vikram', 'Action'),
    ('Vikram', 'Crime'),
    ('Vikram', 'Mystery'),
-- 12. tt32820897 (2025, IMDb 8.3)
    ('Demon Slayer: Kimetsu No Yaiba Infinity Castle', 'Action'),
    ('Demon Slayer: Kimetsu No Yaiba Infinity Castle', 'Adventure'),
    ('Demon Slayer: Kimetsu No Yaiba Infinity Castle', 'Animation'),
    ('Demon Slayer: Kimetsu No Yaiba Infinity Castle', 'Anime'),
-- 13. tt26548265 (2024, IMDb 8.3)
    ('Maharaja', 'Action'),
    ('Maharaja', 'Crime'),
    ('Maharaja', 'Drama'),
-- 14. tt31514146 (2025, IMDb 8.3)
    ('I Swear', 'Biography'),
    ('I Swear', 'Drama'),
-- 15. tt30472557 (2025, IMDb 8.3)
    ('Chainsaw Man - The Movie: Reze Arc', 'Action'),
    ('Chainsaw Man - The Movie: Reze Arc', 'Adventure'),
    ('Chainsaw Man - The Movie: Reze Arc', 'Animation'),
    ('Chainsaw Man - The Movie: Reze Arc', 'Anime'),
-- 16. tt21626284 (2023, IMDb 8.3)
    ('Lost Ladies', 'Comedy'),
    ('Lost Ladies', 'Drama'),
-- 17. tt15398776 (2023, IMDb 8.2)
    ('Oppenheimer', 'Biography'),
    ('Oppenheimer', 'Drama'),
    ('Oppenheimer', 'History'),
-- 18. tt1745960 (2022, IMDb 8.2)
    ('Top Gun: Maverick', 'Action'),
    ('Top Gun: Maverick', 'Drama'),
    ('Top Gun: Maverick', 'Aviation'),
-- 19. tt12042730 (2026, IMDb 8.2)
    ('Project Hail Mary', 'Adventure'),
    ('Project Hail Mary', 'Comedy'),
    ('Project Hail Mary', 'Sci-Fi'),
-- 20. tt10698680 (2022, IMDb 8.2)
    ('K.G.F: Chapter 2', 'Action'),
    ('K.G.F: Chapter 2', 'Crime'),
    ('K.G.F: Chapter 2', 'Drama'),
-- 21. tt33014583 (2025, IMDb 8.2)
    ('Dhurandhar', 'Action'),
    ('Dhurandhar', 'Crime'),
    ('Dhurandhar', 'Thriller'),
-- 22. tt39139925 (2026, IMDb 8.2)
    ('Dhurandhar: The Revenge', 'Action'),
    ('Dhurandhar: The Revenge', 'Crime'),
    ('Dhurandhar: The Revenge', 'Thriller'),
-- 23. tt30953759 (2024, IMDb 8.2)
    ('No Other Land', 'Documentary'),
    ('No Other Land', 'Human Rights'),
-- 24. tt15501640 (2022, IMDb 8.2)
    ('Drishyam 2', 'Crime'),
    ('Drishyam 2', 'Drama'),
    ('Drishyam 2', 'Mystery'),
-- 25. tt10872600 (2021, IMDb 8.1)
    ('Spider-Man: No Way Home', 'Action'),
    ('Spider-Man: No Way Home', 'Adventure'),
    ('Spider-Man: No Way Home', 'Fantasy'),
    ('Spider-Man: No Way Home', 'Superhero'),
-- 26. tt29623480 (2024, IMDb 8.1)
    ('The Wild Robot', 'Adventure'),
    ('The Wild Robot', 'Animation'),
    ('The Wild Robot', 'Family'),
    ('The Wild Robot', 'Sci-Fi'),
-- 27. tt14961016 (2024, IMDb 8.1)
    ('I''m Still Here', 'Biography'),
    ('I''m Still Here', 'Drama'),
    ('I''m Still Here', 'History'),
-- 28. tt15327088 (2022, IMDb 8.1)
    ('Kantara', 'Action'),
    ('Kantara', 'Adventure'),
    ('Kantara', 'Drama'),
-- 29. tt26439764 (2025, IMDb 8.1)
    ('Kantara: A Legend - Chapter 1', 'Action'),
    ('Kantara: A Legend - Chapter 1', 'Adventure'),
    ('Kantara: A Legend - Chapter 1', 'Drama'),
-- 30. tt6791350 (2023, IMDb 7.9)
    ('Guardians of the Galaxy Vol. 3', 'Action'),
    ('Guardians of the Galaxy Vol. 3', 'Adventure'),
    ('Guardians of the Galaxy Vol. 3', 'Comedy'),
    ('Guardians of the Galaxy Vol. 3', 'Sci-Fi'),
    ('Guardians of the Galaxy Vol. 3', 'Superhero'),
-- 31. tt14849194 (2023, IMDb 7.9)
    ('The Holdovers', 'Comedy'),
    ('The Holdovers', 'Drama'),
-- 32. tt3915174 (2022, IMDb 7.9)
    ('Puss in Boots: The Last Wish', 'Action'),
    ('Puss in Boots: The Last Wish', 'Adventure'),
    ('Puss in Boots: The Last Wish', 'Animation'),
-- 33. tt27503384 (2023, IMDb 7.9)
    ('Perfect Days', 'Drama'),
    ('Perfect Days', 'Slice of Life'),
-- 34. tt1877830 (2022, IMDb 7.8)
    ('The Batman', 'Action'),
    ('The Batman', 'Crime'),
    ('The Batman', 'Mystery'),
    ('The Batman', 'Superhero'),
-- 35. tt37287335 (2025, IMDb 7.8)
    ('Obsession', 'Fantasy'),
    ('Obsession', 'Horror'),
    ('Obsession', 'Thriller'),
-- 36. tt22084616 (2026, IMDb 7.8)
    ('Spider-Man: Brand New Day', 'Action'),
    ('Spider-Man: Brand New Day', 'Adventure'),
    ('Spider-Man: Brand New Day', 'Superhero'),
-- 37. tt1016150 (2022, IMDb 7.8)
    ('All Quiet on the Western Front', 'Drama'),
    ('All Quiet on the Western Front', 'War'),
-- 38. tt8178634 (2022, IMDb 7.8)
    ('RRR', 'Action'),
    ('RRR', 'Adventure'),
    ('RRR', 'Drama'),
-- 39. tt13238346 (2023, IMDb 7.8)
    ('Past Lives', 'Drama'),
    ('Past Lives', 'Romance'),
-- 40. tt16277242 (2023, IMDb 7.8)
    ('Society of the Snow', 'Adventure'),
    ('Society of the Snow', 'Biography'),
    ('Society of the Snow', 'Drama'),
-- 41. tt4772188 (2024, IMDb 7.8)
    ('Flow', 'Adventure'),
    ('Flow', 'Animation'),
    ('Flow', 'Family'),
-- 42. tt14905854 (2025, IMDb 7.8)
    ('Hamnet', 'Biography'),
    ('Hamnet', 'Drama'),
    ('Hamnet', 'History'),
-- 43. tt12262116 (2022, IMDb 7.8)
    ('Thirteen Lives', 'Biography'),
    ('Thirteen Lives', 'Drama'),
    ('Thirteen Lives', 'Thriller'),
-- 44. tt14331144 (2021, IMDb 7.8)
    ('Jujutsu Kaisen 0', 'Action'),
    ('Jujutsu Kaisen 0', 'Animation'),
    ('Jujutsu Kaisen 0', 'Fantasy'),
    ('Jujutsu Kaisen 0', 'Anime'),
-- 45. tt10083340 (2022, IMDb 7.8)
    ('Gangubai Kathiawadi', 'Biography'),
    ('Gangubai Kathiawadi', 'Crime'),
    ('Gangubai Kathiawadi', 'Drama'),
-- 46. tt13664684 (2022, IMDb 7.8)
    ('Karthikeya 2', 'Action'),
    ('Karthikeya 2', 'Adventure'),
    ('Karthikeya 2', 'Fantasy'),
-- 47. tt9660502 (2022, IMDb 7.8)
    ('Close', 'Drama'),
    ('Close', 'Coming of Age'),
-- 48. tt6710474 (2022, IMDb 7.7)
    ('Everything Everywhere All at Once', 'Action'),
    ('Everything Everywhere All at Once', 'Adventure'),
    ('Everything Everywhere All at Once', 'Comedy'),
    ('Everything Everywhere All at Once', 'Sci-Fi'),
-- 49. tt14230458 (2023, IMDb 7.7)
    ('Poor Things', 'Comedy'),
    ('Poor Things', 'Drama'),
    ('Poor Things', 'Romance'),
-- 50. tt26743210 (2025, IMDb 7.7)
    ('How to Train Your Dragon', 'Action'),
    ('How to Train Your Dragon', 'Adventure'),
    ('How to Train Your Dragon', 'Comedy');

COMMIT;
