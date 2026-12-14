'use strict';

const assert = require('node:assert/strict');
const test = require('node:test');
const { createSlideSqlServer, validateSelect } = require('../../portal/slide-sql.cjs');
const { createSlideServers } = require('../server.cjs');

const eagleQuery = 'SELECT prey.Name AS Prey, prey.CompoundName AS Habitat ' +
  'FROM Relishes AS r JOIN Animal AS prey ON prey.Name = r.PreyName ' +
  "WHERE r.HunterName = 'Skye the Golden Eagle' ORDER BY prey.Name;";

test('PostgreSQL validation accepts exercise queries and confines slide access', async () => {
  for (const [accepted, text, dataset = 'zoo'] of [
    [true, eagleQuery],
    [true, "SELECT COUNT(*) AS Total, 'DROP TABLE' AS Label FROM Animal; -- harmless"],
    [true, 'SELECT a.Name FROM Animal AS a WHERE a.Name IN (SELECT r.PreyName FROM Relishes AS r);'],
    [true, 'WITH animals AS (SELECT name FROM public.animal) SELECT * FROM animals;'],
    [true, 'SELECT getCustomerSales(2);', 'advanced-sql'],
    [false, 'SELECT name FROM;'],
    [false, 'SELECT name INTO scratch FROM animal;'],
    [false, 'SELECT name FROM animal; SELECT name FROM relishes;'],
    [false, 'UPDATE animal SET name = name;'],
    [false, 'SELECT * FROM pg_catalog.pg_tables;'],
    [false, 'SELECT * FROM keeper;'],
    [false, 'SELECT name FROM animal FOR UPDATE;'],
    [false, 'SELECT getCustomerSales(2);'],
    [false, 'SELECT getCustomerSales(2) FROM products;', 'zoo']
  ]) {
    assert.equal(await validateSelect(text, dataset), accepted, text);
  }
});

async function listen(t, server) {
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => new Promise(resolve => server.close(resolve)));
  return 'http://127.0.0.1:' + server.address().port;
}

test('Viewer enforces origin and relays bounded array results and sanitized errors', async t => {
  let executed = 0;
  const lab = await listen(t, createSlideSqlServer({
    validate: async source => source !== 'bad',
    run: async source => {
      executed++;
      if (source === 'timeout') throw Object.assign(new Error('internal timeout'), { code: '57014' });
      if (source === 'offline') throw Object.assign(new Error('private database connection'), { code: '28P01' });
      return { columns: ['Name', 'Name'], rows: source === 'empty' ? [] : Array.from({ length: 101 }, () => ['Flick', null]) };
    }
  }));
  const page = await listen(t, createSlideServers({ slideSqlServiceUrl: lab }).viewer);
  const post = (body, origin = page) => fetch(page + '/api/slide-sql/run', {
    method: 'POST', headers: { Origin: origin, 'Content-Type': 'application/json' },
    body: JSON.stringify(body)
  });
  assert.equal((await post({ dataset: 'zoo', sql: eagleQuery }, lab)).status, 403);
  assert.equal((await post({ dataset: 'zoo', sql: 'SELECT 1', extra: true })).status, 400);
  assert.equal((await post({ dataset: 'zoo', sql: '1'.repeat(10001) })).status, 400);
  assert.equal((await post({ dataset: 'Zoo', sql: eagleQuery })).status, 400);
  assert.equal((await post({ dataset: 'zoo', sql: 'bad' })).status, 422);
  assert.equal(executed, 0);
  const result = await post({ dataset: 'zoo', sql: eagleQuery });
  assert.equal(result.status, 200);
  const body = await result.json();
  assert.deepEqual(body.columns, ['Name', 'Name']);
  assert.deepEqual(body.rows, Array.from({ length: 100 }, () => ['Flick', null]));
  assert.equal(body.truncated, true);
  const empty = await post({ dataset: 'zoo', sql: 'empty' });
  assert.deepEqual(await empty.json(), { columns: ['Name', 'Name'], rows: [], truncated: false });
  const timeout = await post({ dataset: 'zoo', sql: 'timeout' });
  assert.equal(timeout.status, 504);
  assert.deepEqual(await timeout.json(), { message: 'The query timed out.' });
  const offline = await post({ dataset: 'zoo', sql: 'offline' });
  assert.equal(offline.status, 503);
  assert.deepEqual(await offline.json(), { message: 'The slide database is temporarily unavailable.' });
});
