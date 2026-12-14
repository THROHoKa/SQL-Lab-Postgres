'use strict';

const schemas = {
  Students: {
    Students: ['Matriculation · PK', 'Name', 'Birthday'],
    Lecturers: ['Name · PK', 'Office', 'Tel'],
    Events: ['Name + Semester · PK', 'Room', 'Lecturer → Lecturers.Name'],
    Student_in_Event: ['id · PK', 'Student → Students.Matriculation', 'Event + Semester → Events', 'Grade · nullable']
  },

  Animals: { animal_eats: ['animal', 'eats'] },
  Zoo: {
    Animal: ['Name · PK', 'Birthday', 'CompoundName → Compound', 'HealthCertificateID · nullable'],
    Relishes: ['HunterName + PreyName · PK', 'HunterName → Animal.Name', 'PreyName → Animal.Name']
  },
  Addresses: {
    State: ['StateName · PK', 'Government'],
    Place: ['StateName + PlaceName · PK', 'StateName → State.StateName', 'Type', 'Population'],
    Street: ['StateName + PlaceName + StreetName · PK', 'StateName + PlaceName → Place', 'Type', 'Length']
  },

  BikeStore: {
    categories: ['category_id · PK', 'category_name'],
    brands: ['brand_id · PK', 'brand_name'],
    products: ['product_id · PK', 'product_name', 'brand_id → brands', 'category_id → categories', 'model_year', 'list_price'],
    customers: ['customer_id · PK', 'first_name', 'last_name', 'phone', 'email', 'street', 'city', 'state', 'zip_code'],
    orders: ['order_id · PK', 'customer_id → customers', 'order_status', 'order_date', 'required_date', 'shipped_date', 'store_id → stores', 'staff_id → staffs'],
    order_items: ['order_id + item_id · PK', 'order_id → orders', 'product_id → products', 'quantity', 'list_price', 'discount'],
    staffs: ['staff_id · PK', 'store_id → stores', 'manager_id → staffs', 'first_name', 'last_name', 'email', 'phone', 'active'],
    stores: ['store_id · PK', 'store_name', 'city', 'state', 'street', 'zip_code', 'phone', 'email']
  }
};

function question(kind, task, prefix, answer, suffix = '', tables) {
  return { kind, task, prefix, answer, suffix, tables };
}

const quizzes = {
  students: {
    database: 'Students',
    title: 'Query fundamentals',
    summary: 'Complete SELECT, FROM, and WHERE fragments.',
    questions: [
      question('SELECT', 'Return the name and birthday of each student, in that column order.',
        'SELECT ', 'Name, Birthday', '\nFROM Students;'),
      question('FROM', 'Select the table that contains lecturer names and offices.',
        'SELECT Name, Office\nFROM ', 'Lecturers', ';'),
      question('WHERE', 'Keep students whose matriculation number is 4040 or higher.',
        'SELECT Matriculation, Name\nFROM Students\nWHERE ', 'Matriculation >= 4040', ';'),
      question('SELECT', 'Return the lecture name, semester, and room, in that column order.',
        'SELECT ', 'Name, Semester, Room', '\nFROM Events;'),
      question('WHERE', 'Keep enrollments with a grade that has not been recorded.',
        'SELECT Student, Event, Semester\nFROM Student_in_Event\nWHERE ', 'Grade IS NULL', ';'),
      question('FROM', 'Select the table that records lecture names and terms.',
        'SELECT Name, Semester\nFROM ', 'Events', ';'),
      question('SELECT', 'Count the recorded grades. Leave enrollments without a grade out of the count.',
        'SELECT ', 'COUNT(Grade)', '\nFROM Student_in_Event;'),
      question('WHERE', 'In semester ws25, keep enrollments whose grade is 2.0 or better.',
        'SELECT Student, Event, Grade\nFROM Student_in_Event\nWHERE ', "Semester = 'ws25' AND Grade <= 2.0", ';'),
      question('WHERE', 'List lecturers whose office number begins with A21.',
        'SELECT Name, Office\nFROM Lecturers\nWHERE ', "Office LIKE 'A21%'", ';'),
      question('FROM', 'Join students (s) to their enrollments (b) using the student identifier.',
        'SELECT s.Name, b.Event, b.Semester\nFROM ',
        'Students AS s INNER JOIN Student_in_Event AS b ON s.Matriculation = b.Student', ';')
    ]
  },
  'bike-left-joins': {
    database: 'BikeStore',
    title: 'LEFT JOINs',
    summary: 'Keep bikes and customers even when related rows are missing.',
    questions: [
      question('FROM', 'Use products (p) as the preserved table and join its order lines (i). Keep products without order lines.',
        'SELECT p.product_name, i.order_id\nFROM ',
        'products AS p LEFT JOIN order_items AS i ON p.product_id = i.product_id', ';',
        ['products', 'order_items']),
      question('ON', 'Connect each product to its order lines using the shared key.',
        'SELECT p.product_name, i.quantity\nFROM products AS p\nLEFT JOIN order_items AS i ON ',
        'p.product_id = i.product_id', ';', ['products', 'order_items']),
      question('WHERE', 'Keep products that did not match a single order line.',
        'SELECT p.product_name\nFROM products AS p\nLEFT JOIN order_items AS i ON p.product_id = i.product_id\nWHERE ',
        'i.order_id IS NULL', ';', ['products', 'order_items']),
      question('ON', 'Keep all customers and match only their pending orders, which have status 1.',
        'SELECT c.last_name, o.order_id\nFROM customers AS c\nLEFT JOIN orders AS o ON ',
        'c.customer_id = o.customer_id AND o.order_status = 1', ';', ['customers', 'orders']),
      question('SELECT', 'Show the product name and count of matching order lines. A product with no match must get zero.',
        'SELECT ', 'p.product_name, COUNT(i.order_id)',
        '\nFROM products AS p\nLEFT JOIN order_items AS i ON i.product_id = p.product_id\nGROUP BY p.product_id, p.product_name;', ['products', 'order_items'])
    ]
  },
  'bike-aggregates': {
    database: 'BikeStore',
    title: 'Aggregate functions',
    summary: 'Count rows, average prices, and total sales across joins.',
    questions: [
      question('SELECT', 'Return a single count of all orders.', 'SELECT ', 'COUNT(order_id)', '\nFROM orders;', ['orders']),
      question('SELECT', 'Calculate the mean list price across all products.',
        'SELECT ', 'AVG(list_price)', '\nFROM products;', ['products']),
      question('SELECT', 'Return the total quantity ordered across all order lines.',
        'SELECT ', 'SUM(quantity)', '\nFROM order_items;', ['order_items']),
      question('FROM', 'Join order lines (i) to orders (o) so the fixed filter can restrict the sum to completed orders.',
        'SELECT SUM(i.quantity)\nFROM ',
        'order_items AS i INNER JOIN orders AS o ON o.order_id = i.order_id',
        '\nWHERE o.order_status = 4;', ['order_items', 'orders']),
      question('SELECT', 'Sum the discounted line values. Each line is quantity × list price × (1 − discount).',
        'SELECT ', 'SUM(quantity * list_price * (1 - discount))', '\nFROM order_items;', ['order_items'])
    ]
  },
  'bike-grouping': {
    database: 'BikeStore',
    title: 'Grouping',
    summary: 'Choose grouping keys and filter groups after aggregation.',
    questions: [
      question('GROUP BY', 'Produce one average list price per model year.',
        'SELECT model_year, AVG(list_price)\nFROM products\nGROUP BY ', 'model_year', ';', ['products']),
      question('GROUP BY', 'Count orders separately for each status code.',
        'SELECT order_status, COUNT(order_id)\nFROM orders\nGROUP BY ', 'order_status', ';', ['orders']),
      question('GROUP BY', 'Return one count for each combination of store and order status.',
        'SELECT store_id, order_status, COUNT(order_id)\nFROM orders\nGROUP BY ', 'store_id, order_status', ';', ['orders']),
      question('GROUP BY', 'Return one count per brand. Keep brands separate even if their names match.',
        'SELECT b.brand_name, COUNT(p.product_id)\nFROM brands AS b\nINNER JOIN products AS p ON p.brand_id = b.brand_id\nGROUP BY ',
        'b.brand_id, b.brand_name', ';', ['brands', 'products']),
      question('HAVING', 'Keep customers who placed at least two orders.',
        'SELECT customer_id, COUNT(order_id)\nFROM orders\nGROUP BY customer_id\nHAVING ', 'COUNT(order_id) >= 2', ';', ['orders'])
    ]
  }
};


const zooTables = ['Animal', 'Relishes'];
const foodAnchor = '    SELECT HunterName, PreyName, 1 AS Depth\n    FROM Relishes';
const foodRecursive = '    SELECT f.HunterName, r.PreyName, f.Depth + 1\n    FROM FoodChain AS f\n    INNER JOIN Relishes AS r ON r.HunterName = f.PreyName';
const foodChain = 'WITH RECURSIVE FoodChain AS (\n' + foodAnchor + '\n    UNION ALL\n' + foodRecursive + '\n)\n';
const chainResults = 'SELECT HunterName, PreyName, Depth\nFROM FoodChain;';
const staffAnchor = '    SELECT manager_id AS ManagerID, staff_id AS EmployeeID, 1 AS Depth, staff_id AS FirstHopID\n    FROM staffs';
const staffRecursive = '    SELECT m.ManagerID, e.staff_id, m.Depth + 1, m.FirstHopID\n    FROM Management AS m\n    INNER JOIN staffs AS e ON e.manager_id = m.EmployeeID';
const management = 'WITH RECURSIVE Management AS (\n' + staffAnchor + '\n    WHERE manager_id IS NOT NULL\n    UNION ALL\n' + staffRecursive + '\n)\n';
const reports = 'SELECT g.first_name, e.first_name, m.Depth\nFROM Management AS m\nINNER JOIN staffs AS g ON g.staff_id = m.ManagerID\nINNER JOIN staffs AS e ON e.staff_id = m.EmployeeID';

quizzes['zoo-recursion'] = {
  database: 'Zoo',
  title: 'Food-chain recursion',
  summary: 'Follow predator–prey paths and count indirect prey.',
  questions: [
    question('WHERE', 'Choose Skye the Golden Eagle as the starting hunter in the anchor of the recursive query.',
      'WITH RECURSIVE FoodChain AS (\n' + foodAnchor + '\n    WHERE ', "HunterName = 'Skye the Golden Eagle'",
      '\n    UNION ALL\n' + foodRecursive + '\n)\n' + chainResults, zooTables),
    question('ON', 'Extend a food chain by using its current prey as the hunter for the next relationship.',
      'WITH RECURSIVE FoodChain AS (\n' + foodAnchor + '\n    UNION ALL\n    SELECT f.HunterName, r.PreyName, f.Depth + 1\n    FROM FoodChain AS f\n    INNER JOIN Relishes AS r ON ',
      'r.HunterName = f.PreyName', '\n)\n' + chainResults, zooTables),
    question('SELECT', 'Fill in the expression for depth. Direct prey has depth 1. Each recursive step adds one link.',
      'WITH RECURSIVE FoodChain AS (\n' + foodAnchor + '\n    UNION ALL\n    SELECT f.HunterName, r.PreyName, ',
      'f.Depth + 1', '\n    FROM FoodChain AS f\n    INNER JOIN Relishes AS r ON r.HunterName = f.PreyName\n)\n' + chainResults, zooTables),
    question('WHERE', 'Keep only prey that can be reached from the displayed hunter through at least one intermediate animal.',
      foodChain + 'SELECT DISTINCT HunterName, PreyName\nFROM FoodChain\nWHERE ',
      'Depth >= 2', ';', zooTables),
    question('SELECT', 'For each hunter with indirect prey, count the different prey animals. Count each animal once even if multiple paths lead to it.',
      foodChain + 'SELECT HunterName, ', 'COUNT(DISTINCT PreyName)',
      '\nFROM FoodChain\nWHERE Depth >= 2\nGROUP BY HunterName;', zooTables)
  ]
};

quizzes['bike-recursion'] = {
  database: 'BikeStore',
  title: 'Employee hierarchy recursion',
  summary: 'Follow manager-to-employee links and measure the reporting chain.',
  questions: [
    question('WHERE', 'Keep only rows that have a direct manager in the anchor. Each of these rows starts a manager-to-report path.',
      'WITH RECURSIVE Management AS (\n' + staffAnchor + '\n    WHERE ', 'manager_id IS NOT NULL',
      '\n    UNION ALL\n' + staffRecursive + '\n)\n' + reports + ';', ['staffs']),
    question('ON', 'Take the current employee on the path and find the employees they directly manage.',
      'WITH RECURSIVE Management AS (\n' + staffAnchor + '\n    WHERE manager_id IS NOT NULL\n    UNION ALL\n    SELECT m.ManagerID, e.staff_id, m.Depth + 1, m.FirstHopID\n    FROM Management AS m\n    INNER JOIN staffs AS e ON ',
      'e.manager_id = m.EmployeeID', '\n)\n' + reports + ';', ['staffs']),
    question('WHERE', 'Filter the recursive results so that only direct reports remain.',
      management + reports + '\nWHERE ', 'm.Depth = 1', ';', ['staffs']),
    question('WHERE', 'Show only indirect reports of Jannette David. The fixed join displays the first manager she should contact.',
      management + 'SELECT e.first_name, e.last_name, h.first_name AS NextManager\nFROM Management AS m\nINNER JOIN staffs AS g ON g.staff_id = m.ManagerID\nINNER JOIN staffs AS e ON e.staff_id = m.EmployeeID\nINNER JOIN staffs AS h ON h.staff_id = m.FirstHopID\nWHERE g.first_name = \'Jannette\' AND g.last_name = \'David\' AND ',
      'm.Depth > 1', ';', ['staffs']),
    question('SELECT', 'Calculate how many intermediate managers are between Fabiola Jackson and Layla Terrell. The endpoints are excluded.',
      management + 'SELECT g.first_name, e.first_name, ', 'm.Depth - 1',
      '\nFROM Management AS m\nINNER JOIN staffs AS g ON g.staff_id = m.ManagerID\nINNER JOIN staffs AS e ON e.staff_id = m.EmployeeID\nWHERE g.first_name = \'Fabiola\' AND g.last_name = \'Jackson\' AND e.first_name = \'Layla\' AND e.last_name = \'Terrell\';', ['staffs'])
  ]
};

const addressTables = ['State', 'Place', 'Street'];
const streetPlace = 'FROM Street AS r\nINNER JOIN Place AS p ON r.StateName = p.StateName AND r.PlaceName = p.PlaceName';
quizzes['addresses-joins'] = {
  database: 'Addresses',
  title: 'Joins on composite keys',
  summary: 'Join streets to places and states using the full identifying key.',
  questions: [
    question('ON', 'Join each place to its state using the shared StateName column.',
      'SELECT p.PlaceName, s.StateName\nFROM Place AS p\nINNER JOIN State AS s ON ',
      'p.StateName = s.StateName', ';', ['State', 'Place']),
    question('ON', 'Join streets to places. T-SQL expresses the natural-join idea with ON: match both shared key columns so same-named places in different states stay separate.',
      'SELECT r.StreetName, p.PlaceName, p.StateName\nFROM Street AS r\nINNER JOIN Place AS p ON ',
      'r.StateName = p.StateName AND r.PlaceName = p.PlaceName', ';', ['Street', 'Place']),
    question('ON', 'Complete the three-table join by linking each street’s place to the state it belongs to.',
      'SELECT r.StreetName, p.PlaceName, s.StateName, s.Government\n' + streetPlace + '\nINNER JOIN State AS s ON ',
      'p.StateName = s.StateName', ';', addressTables),
    question('ON', 'List each Main Street alongside the correct city. The Cities CTE contains the two key columns. Match both columns, just as a natural join over those common columns would.',
      'WITH Cities AS (\n    SELECT StateName, PlaceName\n    FROM Place\n    WHERE Type = \'City\'\n)\nSELECT r.StreetName, c.PlaceName, c.StateName\nFROM Street AS r\nINNER JOIN Cities AS c ON ',
      'r.StateName = c.StateName AND r.PlaceName = c.PlaceName', '\nWHERE r.StreetName = \'Main Street\';', ['Street', 'Place']),
    question('SELECT', 'Count the streets in each state. A state with no streets must have a count of zero.',
      'SELECT s.StateName, ', 'COUNT(r.StreetName)',
      '\nFROM State AS s\nLEFT JOIN Place AS p ON p.StateName = s.StateName\nLEFT JOIN Street AS r ON r.StateName = p.StateName AND r.PlaceName = p.PlaceName\nGROUP BY s.StateName;', addressTables)
  ]
};


const animalsTable = ['animal_eats'];
const dietAnchor = '    SELECT animal AS Hunter, eats AS Food, 1 AS Depth\n    FROM animal_eats';
const dietStep = '    SELECT c.Hunter, e.eats, c.Depth + 1\n    FROM FoodChain AS c\n    INNER JOIN animal_eats AS e ON e.animal = c.Food';
const diet = 'WITH RECURSIVE FoodChain AS (\n' + dietAnchor + '\n    UNION ALL\n' + dietStep + '\n)\n';
const hypothetical = "WITH RECURSIVE Links AS (\n    SELECT animal, eats FROM animal_eats\n    UNION ALL\n    SELECT CAST('Grasshopper' AS varchar(30)), CAST('Garter Snake' AS varchar(30))\n),\nFoodChain AS (\n    SELECT CAST('Garter Snake' AS varchar(30)) AS Food, 0 AS Depth,\n           CAST('Garter Snake' AS text) AS FoodPath,\n           CAST('|Garter Snake|' AS text) AS Visited, 0 AS IsCycle\n    UNION ALL\n    SELECT e.eats, c.Depth + 1,\n           CAST(CONCAT(c.FoodPath, ' > ', e.eats) AS text),\n           CAST(CONCAT(c.Visited, e.eats, '|') AS text),\n           CASE WHEN POSITION(CONCAT('|', e.eats, '|') IN c.Visited) > 0 THEN 1 ELSE 0 END\n    FROM FoodChain AS c\n    INNER JOIN Links AS e ON e.animal = c.Food\n    WHERE ";
quizzes['animals-recursion'] = {
  database: 'Animals',
  title: 'Food chains and cycles',
  summary: 'Complete recursive SQL fragments from the original Animals exercise.',
  questions: [
    question('ON', 'Follow the food at the end of each path to the next recorded eating relationship.',
      'WITH RECURSIVE FoodChain AS (\n' + dietAnchor + '\n    UNION ALL\n    SELECT c.Hunter, e.eats, c.Depth + 1\n    FROM FoodChain AS c\n    INNER JOIN animal_eats AS e ON ',
      'e.animal = c.Food', '\n)\nSELECT DISTINCT Hunter, Food FROM FoodChain;', animalsTable),
    question('SELECT', 'Fill in the new depth for the recursive member. The direct relationships start at depth 1.',
      'WITH RECURSIVE FoodChain AS (\n' + dietAnchor + '\n    UNION ALL\n    SELECT c.Hunter, e.eats, ',
      'c.Depth + 1', '\n    FROM FoodChain AS c\n    INNER JOIN animal_eats AS e ON e.animal = c.Food\n)\nSELECT Hunter, Food, Depth FROM FoodChain;', animalsTable),
    question('WHERE', 'Keep only the indirect foods reached by Largemouth Bass. The fixed predicate selects the starting animal.',
      diet + "SELECT DISTINCT Food, Depth FROM FoodChain\nWHERE Hunter = 'Largemouth Bass' AND ",
      'Depth > 1', ';', animalsTable),
    question('SELECT', 'Carry the anchor’s first food forward unchanged in every recursive step. Fill in the expression for that fourth column.',
      'WITH RECURSIVE FoodChain AS (\n    SELECT animal AS Hunter, eats AS Food, 1 AS Depth, eats AS FirstFood\n    FROM animal_eats\n    UNION ALL\n    SELECT c.Hunter, e.eats, c.Depth + 1, ',
      'c.FirstFood', "\n    FROM FoodChain AS c\n    INNER JOIN animal_eats AS e ON e.animal = c.Food\n)\nSELECT Food, FirstFood, Depth FROM FoodChain\nWHERE Hunter = 'Largemouth Bass' AND Depth > 1;", animalsTable),
    question('WHERE', 'The hypothetical Grasshopper-to-Garter-Snake edge creates a cycle. Keep the cycle-closing row, but continue recursion only from rows that have not closed a cycle.',
      hypothetical, 'c.IsCycle = 0', '\n)\nSELECT Depth, FoodPath, IsCycle FROM FoodChain;', animalsTable),
    question('SELECT', 'When more than one recursive path leads to the same food, return the shortest depth for that food.',
      diet + 'SELECT Food, ', 'MIN(Depth)',
      "\nFROM FoodChain\nWHERE Hunter = 'Garter Snake'\nGROUP BY Food;", animalsTable)
  ]
};

const extraQuestions = require('./extra-questions.cjs');
for (const [database, tables] of Object.entries(extraQuestions.schemas)) {
  schemas[database] = { ...schemas[database], ...tables };
}
Object.assign(quizzes, extraQuestions.makeQuizzes(question));

module.exports = { quizzes, schemas };
