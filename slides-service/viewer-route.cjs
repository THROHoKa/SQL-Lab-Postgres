'use strict';

const route = '/api/slide-sql/run';
const maxBody = 64 * 1024;

async function slideSql(request, response, upstream, send) {
  if (request.method !== 'POST') {
    response.setHeader('Allow', 'POST');
    return send(response, 405, { message: 'Use POST for slide SQL.' });
  }
  const host = request.headers.host || '';
  if (!/^(?:127\.0\.0\.1|localhost)(?::\d+)?$/i.test(host) || request.headers.origin !== 'http://' + host) {
    request.resume();
    return send(response, 403, { message: 'Run queries from the local slide viewer.' });
  }
  if (request.headers['content-type']?.split(';')[0].trim().toLowerCase() !== 'application/json') {
    request.resume();
    return send(response, 400, { message: 'Send the query as application/json.' });
  }
  if (!upstream) {
    request.resume();
    return send(response, 503, { message: 'Open this slide in the SQL Lab to run queries.' });
  }

  let length = 0;
  const parts = [];
  for await (const chunk of request.iterator({ destroyOnReturn: false })) {
    length += chunk.length;
    if (length > maxBody) {
      request.resume();
      return send(response, 400, { message: 'The request is too large.' });
    }
    parts.push(chunk);
  }
  try {
    const result = await fetch(new URL(route, upstream), {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: Buffer.concat(parts),
      signal: AbortSignal.timeout(7200)
    });
    if (![200, 400, 422, 429, 503, 504].includes(result.status)) throw new Error('Unexpected SQL service response');
    return send(response, result.status, await result.json());
  } catch (error) {
    if (error.name === 'TimeoutError') return send(response, 504, { message: 'The query timed out.' });
    return send(response, 503, { message: 'The slide database is temporarily unavailable.' });
  }
}

module.exports = { route, slideSql };
