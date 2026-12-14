'use strict';

const crypto = require('node:crypto');
const http = require('node:http');
const { parse } = require('pgsql-parser');
const { createPool, withTransaction } = require('./postgres.cjs');

const maxSql = 10000;
const maxBody = 64 * 1024;
const maxRows = 100;
const maxConcurrent = 2;
const datasets = new Map([
  ['zoo', { database: 'Zoo', user: 'demo_slide_zoo', salt: 'demo-slide-sql:' }],
  ['advanced-sql', { database: 'AdvancedSqlSlides', user: 'demo_slide_advanced', salt: 'demo-slide-sql:advanced:' }],
  ['advanced-sql-trigger', { database: 'AdvancedSqlSlides', user: 'demo_slide_trigger', salt: 'demo-slide-sql:trigger:' }]
]);
const triggerActions = new Set(['audit', 'insert', 'delete', 'update']);

const zooTables = new Set(['animal', 'relishes']);
const advancedTables = new Set(['products', 'customers', 'orders', 'order_items']);
const functions = new Set([
  'abs', 'avg', 'ceil', 'ceiling', 'concat', 'count', 'date_part', 'extract',
  'floor', 'length', 'lower', 'ltrim', 'max', 'min', 'position', 'replace',
  'round', 'rtrim', 'substring', 'sum', 'trim', 'upper'
]);
const advancedFunctions = new Set([
  'getage', 'getcustomersales', 'getabclevel', 'getcumulativesales', 'getcustomerclassification'
]);

async function validateSelect(text, dataset) {
  let parsed;
  try { parsed = await parse(text); }
  catch { return false; }
  const statements = parsed.stmts;
  if (statements.length !== 1 || !statements[0].stmt.SelectStmt) return false;

  const advanced = dataset === 'advanced-sql';
  const tables = advanced ? advancedTables : zooTables;
  const ctes = new Set();
  const relations = [];
  let readsDataset = false;

  function visit(value) {
    if (!value || typeof value !== 'object') return true;
    if (value.CommonTableExpr) ctes.add(value.CommonTableExpr.ctename);
    if (value.RangeVar) relations.push(value.RangeVar);
    if (value.SelectStmt?.intoClause || value.SelectStmt?.lockingClause || value.RangeTableSample ||
        value.RangeFunction || value.RangeTableFunc || value.ParamRef || value.TypeCast?.typeName?.setof) return false;
    if (value.FuncCall) {
      const names = value.FuncCall.funcname.map(part => part.String?.sval);
      const name = names.at(-1);
      const schema = names.length === 2 ? names[0] : undefined;
      if (names.length > 2 || !((!schema || schema === 'pg_catalog') && functions.has(name)) &&
          !(advanced && (!schema || schema === 'public') && advancedFunctions.has(name))) return false;
    }
    return Object.entries(value).every(([key, child]) =>
      (!key.endsWith('Stmt') || key === 'SelectStmt') && visit(child));
  }

  if (!visit(statements[0].stmt)) return false;
  for (const { catalogname, schemaname, relname } of relations) {
    if (catalogname || (schemaname && schemaname !== 'public')) return false;
    if (!schemaname && ctes.has(relname)) continue;
    if (!tables.has(relname)) return false;
    readsDataset = true;
  }
  return readsDataset || advanced;
}

function createSlideSqlRunners(quizPassword) {
  const connections = new Map();

  function poolFor(dataset) {
    if (!connections.has(dataset)) {
      const { database, user, salt } = datasets.get(dataset);
      const password = 'Slide7_' + crypto.createHash('sha256').update(salt + quizPassword).digest('hex');
      connections.set(dataset, createPool(database, user, password, maxConcurrent));
    }
    return connections.get(dataset);
  }

  return {
    async run(text, dataset) {
      return withTransaction(poolFor(dataset), 'BEGIN READ ONLY', async client => {
        // Extended protocol accepts a single statement. The cursor bounds the fetched result.
        await client.query({ text: 'DECLARE slide_rows NO SCROLL CURSOR FOR ' + text, queryMode: 'extended' });
        const { rows, fields } = await client.query({ text: 'FETCH FORWARD ' + (maxRows + 1) + ' FROM slide_rows', rowMode: 'array' });
        return { columns: fields.map(field => field.name), rows };
      });
    },
    async runTrigger(action, enabled) {
      const { rows } = await poolFor('advanced-sql-trigger').query(
        'SELECT public.runTriggerDemo($1, $2) AS snapshot', [action, enabled]);
      return rows[0].snapshot;
    }
  };
}

async function readJson(request) {
  const parts = [];
  let length = 0;
  for await (const chunk of request.iterator({ destroyOnReturn: false })) {
    length += chunk.length;
    if (length > maxBody) {
      request.resume();
      throw new Error('Request too large');
    }
    parts.push(chunk);
  }
  return JSON.parse(Buffer.concat(parts).toString('utf8'));
}

function send(response, status, value) {
  response.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' });
  response.end(JSON.stringify(value));
}

function createSlideSqlServer({ run, runTrigger, validate = validateSelect }) {
  let active = 0;
  return http.createServer({ requestTimeout: 7500 }, async (request, response) => {
    if (request.method !== 'POST' || request.url !== '/api/slide-sql/run') {
      return send(response, 404, { message: 'Slide SQL route not found.' });
    }

    let input;
    try { input = await readJson(request); }
    catch { return send(response, 400, { message: 'Send a JSON request with a dataset and SQL text.' }); }
    if (!input || typeof input !== 'object' || !datasets.has(input.dataset)) {
      return send(response, 400, { message: 'Choose a supported slide dataset.' });
    }
    const trigger = input.dataset === 'advanced-sql-trigger';
    if (trigger) {
      if (Object.keys(input).length !== 3 || !triggerActions.has(input.action) || typeof input.enabled !== 'boolean') {
        return send(response, 400, { message: 'Choose a trigger example and its enabled state.' });
      }
      if (!runTrigger) return send(response, 503, { message: 'This lab does not have the trigger example installed.' });
    } else if (Object.keys(input).length !== 2 || typeof input.sql !== 'string' ||
      input.sql.length > maxSql || !input.sql.trim()) {
      return send(response, 400, { message: 'Enter SQL text of up to 10,000 characters.' });
    }
    if (active >= maxConcurrent) return send(response, 429, { message: 'The lab is busy. Try again shortly.' });

    active++;
    try {
      if (trigger) return send(response, 200, await runTrigger(input.action, input.enabled));
      if (!await validate(input.sql, input.dataset)) {
        return send(response, 422, { message: 'Enter one read-only SELECT on the allowed tables and functions.' });
      }
      const { columns, rows } = await run(input.sql, input.dataset);
      return send(response, 200, { columns, rows: rows.slice(0, maxRows), truncated: rows.length > maxRows });
    } catch (error) {
      if (['57014', '55P03', 'ETIMEDOUT', 'ETIMEOUT'].includes(error.code)) {
        return send(response, 504, { message: 'The query timed out.' });
      }
      if (/^(22|25|42)/.test(error.code || '')) {
        return send(response, 422, { message: 'PostgreSQL could not run the query. Check the columns and expressions.' });
      }
      console.error('Slide SQL unavailable:', error.code || error.name);
      return send(response, 503, { message: 'The slide database is temporarily unavailable.' });
    } finally {
      active--;
    }
  });
}

module.exports = { createSlideSqlServer, createSlideSqlRunners, validateSelect };
