-- Animals | PostgreSQL demo setup
-- Selected North American diet links for a teaching food web. Food names
-- include both species and broader categories. Some links illustrate the
-- diet categories described by the sources below.
-- https://www.allaboutbirds.org/guide/Great_Blue_Heron/lifehistory
-- https://www.allaboutbirds.org/guide/Great_Horned_Owl/lifehistory/
-- https://www.allaboutbirds.org/news/bird-cams-faq-red-tailed-hawk-nest/
-- https://research.fs.usda.gov/feis/species-reviews/vuvu
-- https://www.michigan.gov/dnr/education/michigan-species/fish-species/northern-pike
-- https://www.fws.gov/species/largemouth-bass-micropterus-salmoides
-- https://www.michigandnr.com/publications/pdfs/DNRFishLibrary/ResearchReports/RR1701-RR1800.pdf
-- https://animaldiversity.org/accounts/Thamnophis_marcianus/
-- https://www.tn.gov/twra/wildlife/amphibians/frogs-and-toads/american-bullfrog.html
-- https://www.biokids.umich.edu/critters/Peromyscus_leucopus/
-- https://dwr.virginia.gov/wildlife/rabbit/eastern-cottontail/
-- https://research.fs.usda.gov/feis/species-reviews/mipe

BEGIN;

DROP TABLE IF EXISTS animal_eats;

CREATE TABLE animal_eats (
    animal varchar(30),
    eats varchar(30)
);

INSERT INTO animal_eats (animal, eats) VALUES
    ('Great Blue Heron', 'Yellow Perch'),
    ('Great Blue Heron', 'Bluegill'),
    ('Great Blue Heron', 'American Bullfrog'),
    ('Great Blue Heron', 'Crayfish'),
    ('Great Blue Heron', 'Meadow Vole'),
    ('Great Blue Heron', 'Garter Snake'),
    ('Great Horned Owl', 'Eastern Cottontail'),
    ('Great Horned Owl', 'Meadow Vole'),
    ('Great Horned Owl', 'White-footed Mouse'),
    ('Great Horned Owl', 'American Bullfrog'),
    ('Great Horned Owl', 'Garter Snake'),
    ('Great Horned Owl', 'Beetle'),
    ('Red-tailed Hawk', 'Eastern Cottontail'),
    ('Red-tailed Hawk', 'Meadow Vole'),
    ('Red-tailed Hawk', 'White-footed Mouse'),
    ('Red-tailed Hawk', 'Garter Snake'),
    ('Red Fox', 'Eastern Cottontail'),
    ('Red Fox', 'Meadow Vole'),
    ('Red Fox', 'White-footed Mouse'),
    ('Red Fox', 'Grasshopper'),
    ('Red Fox', 'Beetle'),
    ('Red Fox', 'Berries'),
    ('Northern Pike', 'Yellow Perch'),
    ('Northern Pike', 'Bluegill'),
    ('Northern Pike', 'Minnow'),
    ('Northern Pike', 'American Bullfrog'),
    ('Largemouth Bass', 'Bluegill'),
    ('Largemouth Bass', 'Yellow Perch'),
    ('Largemouth Bass', 'Minnow'),
    ('Largemouth Bass', 'Crayfish'),
    ('Largemouth Bass', 'American Bullfrog'),
    ('Yellow Perch', 'Minnow'),
    ('Yellow Perch', 'Mayfly Nymph'),
    ('Yellow Perch', 'Crayfish'),
    ('Yellow Perch', 'Daphnia'),
    ('Bluegill', 'Mayfly Nymph'),
    ('Bluegill', 'Daphnia'),
    ('Bluegill', 'Midge Larva'),
    ('Garter Snake', 'American Bullfrog'),
    ('Garter Snake', 'Earthworm'),
    ('Garter Snake', 'Minnow'),
    ('Garter Snake', 'Slug'),
    ('American Bullfrog', 'Grasshopper'),
    ('American Bullfrog', 'Beetle'),
    ('American Bullfrog', 'Crayfish'),
    ('American Bullfrog', 'Dragonfly'),
    ('White-footed Mouse', 'Acorns'),
    ('White-footed Mouse', 'Grass Seeds'),
    ('White-footed Mouse', 'Beetle'),
    ('White-footed Mouse', 'Berries'),
    ('Eastern Cottontail', 'Grasses'),
    ('Eastern Cottontail', 'Clover'),
    ('Eastern Cottontail', 'Bark'),
    ('Meadow Vole', 'Grasses'),
    ('Meadow Vole', 'Grass Seeds'),
    ('Meadow Vole', 'Sedges');

-- Fictional cycle edge for the Advanced Recursion exercise.
-- INSERT INTO animal_eats (animal, eats) VALUES ('Grasshopper', 'Garter Snake');

COMMIT;
