'use strict';

const schemas = {
  Movies: { movies: ['movie', 'property'] },
  Zoo: {
    Food: ['Name · PK', 'Category'],
    Eats: ['AnimalName + FoodName · PK', 'AnimalName → Animal.Name', 'FoodName → Food.Name']
  },
  Flights: { flights: ['no · PK', 'start', 'destination', 'departure_time', 'arrival_time'] }
};

function makeQuizzes(question) {
  const viewQuestion = (view, ...parts) => ({ ...question(...parts), view });
  const movieMissing = `WITH Required AS (
    SELECT 'Sci-Fi' AS property UNION ALL SELECT 'Trash'
), Candidates AS (
    SELECT DISTINCT movie FROM movies
), Missing AS (
    SELECT c.movie, r.property
    FROM Candidates AS c CROSS JOIN Required AS r
    EXCEPT
    SELECT movie, property FROM movies
)
`;
  const zooMissing = `WITH Required AS (
    SELECT 'Apple' AS FoodName UNION ALL SELECT 'Carrot' UNION ALL SELECT 'Hay'
), Missing AS (
    SELECT a.Name AS AnimalName, r.FoodName
    FROM Animal AS a CROSS JOIN Required AS r
    EXCEPT
    SELECT AnimalName, FoodName FROM Eats
)
`;
  const flightAnchor = `WITH RECURSIVE Routes AS (
    SELECT destination, arrival_time AS Arrival, 1 AS Legs,
           CAST(CONCAT('|', start, '|', destination, '|') AS text) AS Visited
    FROM flights
    WHERE start = 'Munich'
      AND departure_time >= '2027-04-10T00:00:00'
      AND departure_time < '2027-04-11T00:00:00'
    UNION ALL
`;
  const flightJoin = `,
           CAST(CONCAT(r.Visited, f.destination, '|') AS text)
    FROM Routes AS r
    INNER JOIN flights AS f ON `;
  const flightColumns = '    SELECT f.destination, f.arrival_time, ';
  const flightStep = flightColumns + 'r.Legs + 1' + flightJoin;
  const flightTime = `
       AND f.departure_time >= (r.Arrival + INTERVAL '45 minutes')
       AND f.departure_time <= (r.Arrival + INTERVAL '360 minutes')
    WHERE POSITION(CONCAT('|', f.destination, '|') IN r.Visited) = 0 AND `;
  const flightResult = `
)
SELECT destination, Arrival, Legs FROM Routes;`;
  const cycleAnchor = `WITH RECURSIVE Links AS (
    SELECT animal, eats FROM animal_eats
    UNION ALL
    SELECT CAST('Grasshopper' AS varchar(30)), CAST('Garter Snake' AS varchar(30))
), Paths AS (
    SELECT CAST('Garter Snake' AS varchar(30)) AS Food, 0 AS Depth,
           CAST('|Garter Snake|' AS text) AS Visited, 0 AS IsCycle
    UNION ALL
    SELECT e.eats, c.Depth + 1,
           CAST(CONCAT(c.Visited, e.eats, '|') AS text),
           CASE WHEN POSITION(CONCAT('|', e.eats, '|') IN `;
  const cycleStep = `) > 0 THEN 1 ELSE 0 END
    FROM Paths AS c
    INNER JOIN Links AS e ON e.animal = c.Food
    WHERE c.IsCycle = 0
)
`;
  const cycle = cycleAnchor + 'c.Visited' + cycleStep;
  const net = 'SUM(i.quantity * i.list_price * (1 - i.discount))';

  return {
    'students-views': {
      database: 'Students',
      title: 'Views for grades and enrollment',
      summary: 'Complete view definitions and check the rows each view would expose.',
      questions: [
        viewQuestion('RecordedGrades', 'WHERE', 'Define a view that includes only enrollments with a recorded grade.',
          'SELECT Student, Event, Semester, Grade\nFROM Student_in_Event\nWHERE ',
          'Grade IS NOT NULL', ';', ['Student_in_Event']),
        viewQuestion('LectureEnrollmentCounts', 'SELECT', 'Fill in the count of actual enrollments. A lecture without enrollments should show zero.',
          'SELECT e.Name, e.Semester, ',
          'COUNT(b.id)', ' AS EnrollmentCount\nFROM Events AS e\nLEFT JOIN Student_in_Event AS b ON b.Event = e.Name AND b.Semester = e.Semester\nGROUP BY e.Name, e.Semester;',
          ['Events', 'Student_in_Event']),
        viewQuestion('LecturerDirectory', 'SELECT', 'Expose names and offices, in that order. Omit telephone numbers from the view.',
          'SELECT ', 'Name, Office', '\nFROM Lecturers;', ['Lecturers'])
      ]
    },
    'addresses-views': {
      database: 'Addresses',
      title: 'Views for address reports',
      summary: 'Build reusable views from the composite keys in the Addresses schema.',
      questions: [
        viewQuestion('StreetDirectory', 'ON', 'Join a street to its place with both parts of the place key. Place names can repeat in different states.',
          'SELECT s.StateName, s.PlaceName, s.StreetName, p.Population\nFROM Street AS s\nINNER JOIN Place AS p ON ',
          'p.StateName = s.StateName AND p.PlaceName = s.PlaceName', ';', ['Street', 'Place']),
        viewQuestion('CityDirectory', 'WHERE', 'Keep only places of type City.',
          'SELECT StateName, PlaceName, Population\nFROM Place\nWHERE ', "Type = 'City'", ';', ['Place']),
        viewQuestion('PlaceStreetCounts', 'GROUP BY', 'Group by the full place key to get a separate count for each place and state.',
          'SELECT p.StateName, p.PlaceName, COUNT(s.StreetName) AS StreetCount\nFROM Place AS p\nLEFT JOIN Street AS s ON s.StateName = p.StateName AND s.PlaceName = p.PlaceName\nGROUP BY ',
          'p.StateName, p.PlaceName', ';', ['Place', 'Street'])
      ]
    },
    'movies-division': {
      database: 'Movies',
      title: 'Division by movie properties',
      summary: 'Find films with every requested tag using two set differences.',
      questions: [
        question('WHERE', 'Return the movie-property pairs that can satisfy the Sci-Fi or Trash requirements.',
          'SELECT movie, property FROM movies\nWHERE ', "property IN ('Sci-Fi', 'Trash')", ';', ['movies']),
        question('SELECT', 'Complete the second SELECT of the inner EXCEPT. Which two columns represent an existing movie-tag pair?',
          "WITH Required AS (SELECT 'Sci-Fi' AS property UNION ALL SELECT 'Trash')\nSELECT c.movie, r.property\nFROM (SELECT DISTINCT movie FROM movies) AS c CROSS JOIN Required AS r\nEXCEPT\nSELECT ",
          'movie, property', ' FROM movies;', ['movies']),
        question('SELECT', 'Finish the outer EXCEPT by identifying the films missing at least one requested tag.',
          movieMissing + 'SELECT movie FROM Candidates\nEXCEPT\nSELECT ', 'movie', ' FROM Missing;', ['movies'])
      ]
    },
    'zoo-division': {
      database: 'Zoo',
      title: 'Division by diet requirements',
      summary: 'Find animals recorded as eating every food in a request.',
      questions: [
        question('SELECT', 'Select the animal and food keys, in that order, for each recorded feeding relationship.',
          'SELECT ', 'AnimalName, FoodName', ' FROM Eats;', ['Eats', 'Food', 'Animal']),
        question('ON', 'Join candidate animals to their missing requirements so you can inspect which foods each animal still needs.',
          zooMissing + 'SELECT a.Name, m.FoodName\nFROM Animal AS a\nINNER JOIN Missing AS m ON ',
          'a.Name = m.AnimalName', ';', ['Animal', 'Eats']),
        question('SELECT', 'Remove animals with any missing required food. Select the key for the outer EXCEPT.',
          zooMissing + 'SELECT Name FROM Animal\nEXCEPT\nSELECT ', 'AnimalName', ' FROM Missing;', ['Animal', 'Eats'])
      ]
    },
    'flights-recursion': {
      database: 'Flights',
      title: 'Recursive flight connections',
      summary: 'Extend an itinerary using matching cities, legal layovers, and a leg limit.',
      questions: [
        question('ON', 'A connection starts where the previous flight landed. Fill in the city join. The layover rules are already supplied.',
          flightAnchor + flightStep, 'f.start = r.destination', flightTime + 'r.Legs < 3' + flightResult, ['flights']),
        question('SELECT', 'Take one more flight. Replace the missing expression with the new leg count.',
          flightAnchor + flightColumns, 'r.Legs + 1',
          flightJoin + 'f.start = r.destination' + flightTime + 'r.Legs < 3' + flightResult, ['flights']),
        question('WHERE', 'Allow at most three flights total. Which existing routes can take one more flight?',
          flightAnchor + flightStep + 'f.start = r.destination' + flightTime,
          'r.Legs < 3', flightResult, ['flights'])
      ]
    },
    'animals-cycle-detection': {
      database: 'Animals',
      title: 'Detecting a cycle on a path',
      summary: 'Track visited animals and isolate the row that closes a cycle.',
      questions: [
        question('SELECT', 'Search for the next animal in the visited names from the current branch.',
          cycleAnchor, 'c.Visited', cycleStep + 'SELECT Food, Depth, IsCycle FROM Paths;', ['animal_eats']),
        question('WHERE', 'Return only rows where a repeated animal closed a cycle.',
          cycle + 'SELECT Food, Depth, Visited FROM Paths\nWHERE ',
          'IsCycle = 1', ';', ['animal_eats']),
        question('SELECT', 'Return the first depth at which any branch closes a cycle.',
          cycle + 'SELECT ', 'MIN(Depth)',
          ' FROM Paths\nWHERE IsCycle = 1;', ['animal_eats'])
      ]
    },
    'bike-order-totals': {
      database: 'BikeStore',
      title: 'Sales totals after discounts',
      summary: 'Aggregate discounted sales on order lines and across stores.',
      questions: [
        question('SELECT', 'Find net revenue per order. Each line contributes quantity times unit price times one minus the discount.',
          'SELECT i.order_id, ', net, ' AS NetRevenue\nFROM order_items AS i\nGROUP BY i.order_id;', ['order_items']),
        question('GROUP BY', 'Group the order lines by store number so the result shows one total per store.',
          'SELECT o.store_id, ' + net + ' AS NetRevenue\nFROM orders AS o\nINNER JOIN order_items AS i ON i.order_id = o.order_id\nGROUP BY ',
          'o.store_id', ';', ['orders', 'order_items']),
        question('HAVING', 'Keep only orders with more than five bikes in total, counting quantities rather than order lines.',
          'SELECT i.order_id, SUM(i.quantity) AS Units\nFROM order_items AS i\nGROUP BY i.order_id\nHAVING ',
          'SUM(i.quantity) > 5', ';', ['order_items']),
        question('SELECT', 'Give equal weight to each order when calculating the average order value.',
          'WITH OrderTotals AS (\n    SELECT i.order_id, ' + net + ' AS NetRevenue\n    FROM order_items AS i\n    GROUP BY i.order_id\n)\nSELECT ',
          'AVG(NetRevenue)', ' FROM OrderTotals;', ['order_items'])
      ]
    }
  };
}

module.exports = { makeQuizzes, schemas };
