-- PostgreSQL setup. Rebuilds the demo tables in the selected database.
-- Names, populations, and street lengths are fictional.
-- Run the entire script in DbGate or psql.

BEGIN;

DROP TABLE IF EXISTS Street;
    DROP TABLE IF EXISTS Place;
    DROP TABLE IF EXISTS State;

CREATE TABLE State (
    StateName varchar(80) NOT NULL,
    Government varchar(60) NOT NULL,
    CONSTRAINT PK_State PRIMARY KEY (StateName)
);

CREATE TABLE Place (
    StateName varchar(80) NOT NULL,
    PlaceName varchar(80) NOT NULL,
    Type varchar(30) NOT NULL,
    Population int NOT NULL,
    CONSTRAINT PK_Place PRIMARY KEY (StateName, PlaceName),
    CONSTRAINT FK_Place_State FOREIGN KEY (StateName) REFERENCES State (StateName),
    CONSTRAINT CK_Place_NonnegativePopulation CHECK (Population >= 0)
);

CREATE TABLE Street (
    StateName varchar(80) NOT NULL,
    PlaceName varchar(80) NOT NULL,
    StreetName varchar(80) NOT NULL,
    Type varchar(30) NOT NULL,
    Length decimal(10, 2) NOT NULL, -- Metres
    CONSTRAINT PK_Street PRIMARY KEY (StateName, PlaceName, StreetName),
    CONSTRAINT FK_Street_Place FOREIGN KEY (StateName, PlaceName)
        REFERENCES Place (StateName, PlaceName),
    CONSTRAINT CK_Street_PositiveLength CHECK (Length > 0)
);

INSERT INTO State (StateName, Government) VALUES
    ('Northvale', 'Parliamentary Republic'),
    ('Eastmarch', 'Federal Republic'),
    ('Westhaven', 'Constitutional Monarchy'),
    ('Southridge', 'Parliamentary Republic'),
    ('Isle of Fern', 'Elected Council');

INSERT INTO Place (StateName, PlaceName, Type, Population) VALUES
    ('Northvale', 'Springfield', 'City', 126400),
    ('Northvale', 'Riverside', 'Town', 18750),
    ('Northvale', 'Ash Hollow', 'Village', 640),
    ('Northvale', 'Pine Crossing', 'Hamlet', 85),
    ('Eastmarch', 'Springfield', 'Town', 21450),
    ('Eastmarch', 'Lakeview', 'City', 89000),
    ('Eastmarch', 'Millbrook', 'Village', 1840),
    ('Eastmarch', 'Hillview', 'Hamlet', 240),
    ('Westhaven', 'Riverside', 'City', 75700),
    ('Westhaven', 'Bayport', 'Town', 26800),
    ('Westhaven', 'Hillview', 'Village', 1120),
    ('Southridge', 'Springfield', 'Village', 2380),
    ('Southridge', 'Fairview', 'Town', 32100),
    ('Southridge', 'Red Hollow', 'Hamlet', 72);

INSERT INTO Street (StateName, PlaceName, StreetName, Type, Length) VALUES
    ('Northvale', 'Springfield', 'Main Street', 'Street', 1250.00),
    ('Northvale', 'Springfield', 'Market Street', 'Street', 680.50),
    ('Northvale', 'Springfield', 'Station Road', 'Road', 1710.00),
    ('Northvale', 'Springfield', 'Maple Avenue', 'Avenue', 2080.00),
    ('Northvale', 'Springfield', 'Orchard Lane', 'Lane', 410.00),
    ('Northvale', 'Riverside', 'Main Street', 'Street', 920.00),
    ('Northvale', 'Riverside', 'River Road', 'Road', 2400.00),
    ('Northvale', 'Riverside', 'Bridge Lane', 'Lane', 335.50),
    ('Northvale', 'Ash Hollow', 'Main Street', 'Street', 320.00),
    ('Northvale', 'Ash Hollow', 'Hill Lane', 'Lane', 210.00),
    ('Eastmarch', 'Springfield', 'Main Street', 'Street', 760.00),
    ('Eastmarch', 'Springfield', 'Market Street', 'Street', 440.00),
    ('Eastmarch', 'Springfield', 'Church Lane', 'Lane', 185.00),
    ('Eastmarch', 'Lakeview', 'Main Street', 'Street', 1880.00),
    ('Eastmarch', 'Lakeview', 'Market Street', 'Street', 970.00),
    ('Eastmarch', 'Lakeview', 'Station Road', 'Road', 1245.00),
    ('Eastmarch', 'Lakeview', 'Lake Avenue', 'Avenue', 2640.00),
    ('Eastmarch', 'Millbrook', 'Mill Road', 'Road', 580.00),
    ('Eastmarch', 'Millbrook', 'Main Street', 'Street', 370.00),
    ('Westhaven', 'Riverside', 'Main Street', 'Street', 1710.00),
    ('Westhaven', 'Riverside', 'Market Street', 'Street', 820.00),
    ('Westhaven', 'Riverside', 'Station Road', 'Road', 1470.00),
    ('Westhaven', 'Riverside', 'Quay Road', 'Road', 1140.00),
    ('Westhaven', 'Riverside', 'Bridge Lane', 'Lane', 450.25),
    ('Westhaven', 'Bayport', 'Harbour Road', 'Road', 1750.00),
    ('Westhaven', 'Bayport', 'Market Street', 'Street', 510.00),
    ('Westhaven', 'Bayport', 'Gull Lane', 'Lane', 260.00),
    ('Westhaven', 'Hillview', 'Hill Lane', 'Lane', 190.00),
    ('Southridge', 'Springfield', 'Main Street', 'Street', 415.00),
    ('Southridge', 'Springfield', 'Station Road', 'Road', 820.00),
    ('Southridge', 'Springfield', 'Orchard Lane', 'Lane', 152.50),
    ('Southridge', 'Fairview', 'Main Street', 'Street', 990.00),
    ('Southridge', 'Fairview', 'Station Road', 'Road', 1345.00),
    ('Southridge', 'Fairview', 'Park Avenue', 'Avenue', 1100.00);

COMMIT;
