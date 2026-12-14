-- Historical nine-row food web used by the original cycle worksheet.
-- Run in a separate scratch database to retain the current Animals lab dataset.
BEGIN;

DROP TABLE IF EXISTS animal_eats;
CREATE TABLE animal_eats (
    animal varchar(30),
    eats varchar(30)
);

INSERT INTO animal_eats (animal, eats) VALUES
    ('Ape', 'Apple'),
    ('Ape', 'Banana'),
    ('Ape', 'Frog'),
    ('Fly', 'Apple'),
    ('Fly', 'Sugarwater'),
    ('Frog', 'Fly'),
    ('Jackal', 'Ape'),
    ('Wolf', 'Apple'),
    ('Wolf', 'Jackal');

COMMIT;
