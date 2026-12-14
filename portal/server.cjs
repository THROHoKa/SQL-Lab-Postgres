'use strict';

const crypto = require('node:crypto');
const fs = require('node:fs/promises');
const http = require('node:http');
const path = require('node:path');
const { quizzes, schemas } = require('./questions.cjs');

const site = path.join(__dirname, 'public');
const own = (object, key) => Object.hasOwn(object, key);
const aggregate = ['AS', 'COUNT', 'SUM', 'AVG', 'MIN', 'MAX', 'DISTINCT', 'COALESCE'];
const predicate = ['IS', 'NULL', 'NOT', 'AND', 'OR', 'IN', 'LIKE'];
const join = ['AS', 'INNER', 'LEFT', 'OUTER', 'JOIN', 'ON', 'IS', 'NULL', 'NOT', 'AND', 'OR'];
const keywords = {
  SELECT: new Set(aggregate),
  FROM: new Set(join),
  ON: new Set(predicate),
  WHERE: new Set(predicate),
  'GROUP BY': new Set(),
  HAVING: new Set([...predicate, ...aggregate])
};
const tokens = /\s+|'(?:[^']|'')*'|"[A-Za-z_][A-Za-z_0-9]*"|[A-Za-z_][A-Za-z_0-9]*|\d+(?:\.\d+)?|<=|>=|<>|!=|[.,()*+\/=<>-]/gy;

function compileFragment(fragment, kind, schema) {
  if (typeof fragment !== 'string' || !fragment.trim() || fragment.length > 700) {
    throw new Error('Enter a SQL fragment of up to 700 characters.');
  }
  if (/--|\/\*|\*\//.test(fragment)) throw new Error('Comments are outside the fragment.');
  const words = keywords[kind];
  const identifiers = new Set(['public', 's', 'b', 'p', 'i', 'o', 'c', 'e', 'l', 'r', 'a', 'f']);
  for (const [table, columns] of Object.entries(schema)) {
    identifiers.add(table.toLowerCase());
    for (const column of columns) {
      for (const name of column.split(/ (?:·|→) /)[0].split(' + ')) identifiers.add(name.toLowerCase());
    }
  }

  const parameters = [];
  const output = [];
  let joins = 0;
  let index = 0;
  while (index < fragment.length) {
    tokens.lastIndex = index;
    const match = tokens.exec(fragment);
    if (!match) throw new Error('Unexpected character at position ' + (index + 1) + '.');
    index = tokens.lastIndex;
    const token = match[0];
    if (!token.trim()) continue;
    if (output.length >= 100) throw new Error('The fragment contains too many tokens.');

    if (token.startsWith("'")) {
      const value = token.slice(1, -1).replaceAll("''", "'");
      if (value.length > 80) throw new Error('A text value in this exercise can be at most 80 characters.');
      output.push('$' + (parameters.length + 1));
      parameters.push(value);
    } else if (/^\d/.test(token)) {
      const value = Number(token);
      if (!Number.isFinite(value) || value > 1e9) throw new Error('Use a smaller number for this exercise.');
      output.push('$' + (parameters.length + 1) + (token.includes('.') ? '::numeric' : '::integer'));
      parameters.push(token);
    } else if (/^[A-Za-z_"]/.test(token)) {
      const quoted = token.startsWith('"');
      const identifier = quoted ? token.slice(1, -1) : token;
      const upper = identifier.toUpperCase();
      if (!quoted && words.has(upper)) {
        if (upper === 'JOIN' && ++joins > 1) throw new Error('Use at most one join in this fragment.');
        output.push(upper);
      } else {
        if (kind === 'FROM' && !identifiers.has(identifier.toLowerCase())) {
          throw new Error('Unknown table, column, or alias: ' + identifier + '.');
        }
        output.push('"' + (quoted ? identifier : identifier.toLowerCase()) + '"');
      }
    } else {
      if (kind === 'FROM' && token === ',') throw new Error('Use an explicit JOIN in the FROM fragment.');
      output.push(token);
    }
  }
  return { text: output.join(' '), parameters };
}

function resultMatches(actual, expected) {
  if (actual.width !== expected.width || actual.rows.length !== expected.rows.length) return false;
  const serialize = rows => rows.map(row => JSON.stringify(row)).sort();
  const actualRows = serialize(actual.rows);
  const expectedRows = serialize(expected.rows);
  return actualRows.every((row, i) => row === expectedRows[i]);
}

function createLabServer({ password, dbgatePort, courseRoot, compare, probe, slidesServiceUrl, slidesPort = 8090 }) {
  const secret = crypto.createHmac('sha256', password).update('demo-quiz-progress-v1').digest();
  const signature = encoded => crypto.createHmac('sha256', secret).update(encoded).digest('base64url');

  function getProgress(request) {
    const empty = Object.fromEntries(Object.keys(quizzes).map(id => [id, 0]));
    const token = (request.headers.cookie || '').split(/;\s*/).find(part => part.startsWith('lab-progress='));
    if (!token) return empty;
    const [encoded, supplied] = token.slice('lab-progress='.length).split('.');
    if (!encoded || !supplied || supplied.length !== 43) return empty;
    const actual = Buffer.from(supplied);
    const expected = Buffer.from(signature(encoded));
    if (actual.length !== expected.length || !crypto.timingSafeEqual(actual, expected)) return empty;
    try {
      const recorded = JSON.parse(Buffer.from(encoded, 'base64url'));
      return Object.fromEntries(Object.entries(quizzes).map(([id, quiz]) => [
        id, Number.isInteger(recorded[id]) ? Math.min(quiz.questions.length, Math.max(0, recorded[id])) : 0
      ]));
    } catch { return empty; }
  }

  function storeProgress(response, progress) {
    const encoded = Buffer.from(JSON.stringify(progress)).toString('base64url');
    response.setHeader('Set-Cookie',
      'lab-progress=' + encoded + '.' + signature(encoded) +
      '; Path=/; Max-Age=31536000; HttpOnly; SameSite=Strict');
  }

  function send(response, status, payload) {
    response.writeHead(status, {'Content-Type': 'application/json; charset=utf-8'});
    response.end(JSON.stringify(payload));
  }

  function quizCard(id, progress) {
    const quiz = quizzes[id];
    const total = quiz.questions.length;
    return { id, title: quiz.title, database: quiz.database, summary: quiz.summary,
      score: progress[id], total, passed: progress[id] === total };
  }

  function currentQuestion(id, progress) {
    const quiz = quizzes[id];
    const index = progress[id];
    if (index >= quiz.questions.length) return { ...quizCard(id, progress), question: null };
    const { task, kind, prefix, suffix, tables, view } = quiz.questions[index];
    // The grader runs the defining SELECT with the read-only quiz login.
    const displayPrefix = view ? 'CREATE VIEW ' + view + ' AS\n' + prefix : prefix;
    const instructions = view ? task + ' The lab checks the rows the view would return.' : task;
    const allTables = Object.entries(schemas[quiz.database]);
    return { ...quizCard(id, progress), question: { index, task: instructions, kind, prefix: displayPrefix, suffix,
      schema: allTables.filter(([name]) => !tables || tables.includes(name)) } };
  }

  async function getMaterials() {
    const groups = [];
    for (const folder of await fs.readdir(courseRoot, { withFileTypes: true })) {
      if (!folder.isDirectory() || !/^[A-Za-z][A-Za-z0-9_]{0,62}$/.test(folder.name)) continue;
      const entries = await fs.readdir(path.join(courseRoot, folder.name), { withFileTypes: true });
      const sql = entries.filter(entry => entry.isFile() && /^[^.].*\.sql$/i.test(entry.name))
        .map(entry => entry.name).sort((a, b) => a.localeCompare(b, 'en'));
      const names = sql.filter(name => /_task\.sql$/i.test(name));
      const files = sql.filter(name => !/_task\.sql$/i.test(name));
      if (names.length || files.some(name => name.toLowerCase() === folder.name.toLowerCase() + '.sql')) {
        groups.push({ folder: folder.name, names, files });
      }
    }
    return groups.sort((a, b) => a.folder.localeCompare(b.folder, 'en'));
  }

  async function readBody(request) {
    let size = 0;
    const chunks = [];
    for await (const chunk of request) {
      size += chunk.length;
      if (size > 4096) throw new Error('Request is too large.');
      chunks.push(chunk);
    }
    return JSON.parse(Buffer.concat(chunks).toString('utf8'));
  }

  return http.createServer({requestTimeout: 10000}, async (request, response) => {
    response.setHeader('Cache-Control', 'no-store');
    response.setHeader('X-Content-Type-Options', 'nosniff');
    response.setHeader('Content-Security-Policy', "default-src 'self'; base-uri 'none'; frame-ancestors 'none'; form-action 'self'");
    const host = request.headers.host || '';
    if (!/^(?:127\.0\.0\.1|localhost)(?::\d+)?$/i.test(host)) {
      return send(response, 403, {message: 'Use the local lab address.'});
    }

    try {
      const url = new URL(request.url, 'http://' + host);
      const route = url.pathname;
      const progress = getProgress(request);
      if (request.method === 'GET') {
        if (route.startsWith('/open-in-dbgate/')) {
          const page = await fs.readFile(path.join(site, 'open-query.html'));
          response.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
          return response.end(page);
        }
        if (route === '/api/slides') {
          if (!slidesServiceUrl) {
            return send(response, 200, { configured: false, state: 'idle', active: null, lastError: null, slidesPort });
          }
          try {
            const upstream = await fetch(new URL('/status', slidesServiceUrl), { signal: AbortSignal.timeout(3000) });
            if (!upstream.ok) throw new Error('Slide status unavailable');
            return send(response, 200, { ...await upstream.json(), slidesPort });
          } catch {
            return send(response, 503, { message: 'The slide service is temporarily unavailable.' });
          }
        }
        if (route === '/healthz') {
          await probe();
          return send(response, 200, {ready: true});
        }
        if (route === '/api/lab') {
          return send(response, 200, { dbgatePort, quizzes: Object.keys(quizzes).map(id => quizCard(id, progress)),
            materials: await getMaterials() });
        }
        if (route.startsWith('/api/quiz/')) {
          const id = route.slice('/api/quiz/'.length);
          return own(quizzes, id) ? send(response, 200, currentQuestion(id, progress)) : send(response, 404, {});
        }
        if (route.startsWith('/materials/') || route.startsWith('/api/materials/')) {
          const editor = route.startsWith('/api/materials/');
          const root = editor ? '/api/materials/' : '/materials/';
          let parts;
          try { parts = route.slice(root.length).split('/').map(decodeURIComponent); }
          catch { return send(response, 404, {}); }
          const [folder, file, rest] = parts;
          const materials = await getMaterials();
          if (rest !== undefined || !materials.some(group => group.folder === folder && (group.names.includes(file) || group.files.includes(file)))) {
            return send(response, 404, {});
          }
          const content = await fs.readFile(path.join(courseRoot, folder, file));
          if (editor) {
            const database = folder === 'Bikestore' ? 'BikeStore' : folder;
            const title = database + ' · ' + file.replace(/(?:_task)?\.sql$/i, '');
            let sql;
            try { sql = new TextDecoder('utf-8', { fatal: true }).decode(content); }
            catch { sql = new TextDecoder('windows-1252').decode(content); }
            return send(response, 200, { dbgatePort, database: database.toLowerCase(), title, sql });
          }
          const safeName = file.replace(/[^A-Za-z0-9._ -]/g, '_');
          const encodedName = encodeURIComponent(file).replace(/['()*]/g, char => '%' + char.charCodeAt(0).toString(16));
          response.writeHead(200, {
            'Content-Type': 'application/sql',
            'Content-Disposition': 'attachment; filename="' + safeName + '"; filename*=UTF-8\'\'' + encodedName
          });
          return response.end(content);
        }
        const assets = {
          '/': ['index.html', 'text/html'],
          '/app.js': ['app.js', 'text/javascript'],
          '/open-query.js': ['open-query.js', 'text/javascript'],
          '/style.css': ['style.css', 'text/css'],
          '/th-rosenheim.svg': ['th-rosenheim.svg', 'image/svg+xml']
        };
        if (own(assets, route)) {
          const [asset, type] = assets[route];
          const content = await fs.readFile(path.join(site, asset));
          response.writeHead(200, {'Content-Type': type + '; charset=utf-8'});
          return response.end(content);
        }
      }

      if (request.method === 'POST' && route === '/api/slides/update') {
        if (request.headers.origin !== 'http://' + host ||
            request.headers['content-type']?.split(';')[0].trim().toLowerCase() !== 'application/json') {
          return send(response, 403, { message: 'Submit from the local lab origin.' });
        }
        let body;
        try { body = await readBody(request); }
        catch { return send(response, 400, { message: 'Send an empty JSON object.' }); }
        if (!body || Array.isArray(body) || typeof body !== 'object' || Object.keys(body).length) {
          return send(response, 400, { message: 'Send an empty JSON object.' });
        }
        if (!slidesServiceUrl) return send(response, 503, { message: 'The slide repository is not configured.' });
        try {
          const upstream = await fetch(new URL('/update', slidesServiceUrl), {
            method: 'POST', signal: AbortSignal.timeout(3000)
          });
          if (![202, 503].includes(upstream.status)) throw new Error('Slide update unavailable');
          return send(response, upstream.status, await upstream.json());
        } catch {
          return send(response, 503, { message: 'The slide service is temporarily unavailable.' });
        }
      }

      if (request.method === 'POST' && route === '/api/answers') {
        if (request.headers.origin !== 'http://' + host ||
            !request.headers['content-type']?.startsWith('application/json')) {
          return send(response, 403, {message: 'Submit from the lab page.'});
        }

        let submission;
        try { submission = await readBody(request); }
        catch { return send(response, 400, {message: 'Submit a valid answer.'}); }
        if (!submission || !own(quizzes, submission.id)) return send(response, 404, {message: 'Quiz not found.'});
        const quiz = quizzes[submission.id];
        const index = progress[submission.id];
        if (submission.index !== index || index >= quiz.questions.length) {
          return send(response, 409, {message: 'Your quiz progress changed. Reload this exercise.'});
        }
        const question = quiz.questions[index];
        let compiled;
        try { compiled = compileFragment(submission.fragment, question.kind, schemas[quiz.database]); }
        catch (error) {
          return send(response, 422, {code: 'FRAGMENT', message: error.message});
        }

        let result;
        try {
          result = await compare(quiz.database,
            question.prefix + compiled.text + question.suffix, compiled.parameters,
            question.prefix + question.answer + question.suffix);
        } catch (error) {
          if (/^[0-9A-Z]{5}$/.test(error.code || '') && error.fromStudent) {
            return send(response, 422, {code: 'SQL ' + error.code, message: error.message.slice(0, 300)});
          }
          throw error;
        }
        if (!resultMatches(result.actual, result.expected)) {
          return send(response, 422, {
            code: 'RESULT',
            message: 'SQL ran, but the result did not match. Your query returned ' +
              result.actual.rows.length + ' row(s) and ' + result.actual.width + ' column(s).'
          });
        }
        progress[submission.id]++;
        storeProgress(response, progress);
        return send(response, 200, {message: 'Correct. Your result matches.', rows: result.actual.rows.length,
          ...quizCard(submission.id, progress)});
      }
      return send(response, 404, {message: 'Not found.'});
    } catch (error) {
      console.error('Lab request failed:', error.code || error.name);
      return send(response, 503, {message: 'The lab database is temporarily unavailable.'});
    }
  });
}

function databaseAccess(password) {
  const { createPool, withTransaction } = require('./postgres.cjs');
  const pools = new Map();

  function poolFor(database) {
    if (!pools.has(database)) pools.set(database, createPool(database, 'demo_quiz', password));
    return pools.get(database);
  }

  async function query(client, text, values) {
    const { rows, fields } = await client.query({ text, values, rowMode: 'array', queryMode: 'extended' });
    const numeric = new Set([20, 21, 23, 700, 701, 1700]);
    return {
      width: fields.length,
      rows: rows.map(row => row.map((value, i) => value !== null && numeric.has(fields[i].dataTypeID)
        ? String(value).replace(/(\.\d*?[1-9])0+$|\.0+$/, '$1') : value))
    };
  }

  return {
    async probe() {
      for (const [database, tables] of Object.entries(schemas)) {
        const table = Object.keys(tables)[0].toLowerCase();
        await poolFor(database).query('SELECT 1 FROM public."' + table + '" LIMIT 1');
      }
    },
    async compare(database, actualText, parameters, expectedText) {
      return withTransaction(poolFor(database), 'BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY', async client => {
        const expected = await query(client, expectedText, []);
        try {
          const actual = await query(client, actualText, parameters);
          return { actual, expected };
        } catch (error) {
          error.fromStudent = true;
          throw error;
        }
      });
    }
  };
}

if (require.main === module) {
  const password = process.env.QUIZ_DB_PASSWORD;
  if (!password) throw new Error('QUIZ_DB_PASSWORD must be set.');
  const dbgatePort = Number(process.env.DBGATE_PORT || 3000);
  if (!Number.isInteger(dbgatePort) || dbgatePort < 1 || dbgatePort > 65535) throw new Error('Invalid DbGate port.');
  const slidesPort = Number(process.env.SLIDES_PORT || 8090);
  if (!Number.isInteger(slidesPort) || slidesPort < 1 || slidesPort > 65535) throw new Error('Invalid slides port.');
  const slidesServiceUrl = process.env.SLIDES_SERVICE_URL;
  const service = createLabServer({
    password, dbgatePort, slidesPort, slidesServiceUrl, courseRoot: process.env.COURSE_ROOT || '/course', ...databaseAccess(password)
  });
  service.listen(8080, '0.0.0.0');
  const { createSlideSqlServer, createSlideSqlRunners } = require('./slide-sql.cjs');
  createSlideSqlServer(createSlideSqlRunners(password)).listen(8081, '0.0.0.0');
}

module.exports = { createLabServer, compileFragment, resultMatches, databaseAccess };
