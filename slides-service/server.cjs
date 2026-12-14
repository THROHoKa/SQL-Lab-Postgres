'use strict';

const http = require('node:http');
const fs = require('node:fs/promises');
const path = require('node:path');
const { pipeline } = require('node:stream/promises');
const { route: slideSqlRoute, slideSql } = require('./viewer-route.cjs');
const { createSlideStore, revisionPattern, safeSegment, SlideImportError } = require('./store.cjs');

const mediaTypes = new Map([
  ['.html', 'text/html; charset=utf-8'], ['.htm', 'text/html; charset=utf-8'],
  ['.css', 'text/css; charset=utf-8'], ['.js', 'text/javascript; charset=utf-8'],
  ['.mjs', 'text/javascript; charset=utf-8'], ['.json', 'application/json; charset=utf-8'],
  ['.txt', 'text/plain; charset=utf-8'], ['.svg', 'image/svg+xml'],
  ['.png', 'image/png'], ['.jpg', 'image/jpeg'], ['.jpeg', 'image/jpeg'],
  ['.gif', 'image/gif'], ['.webp', 'image/webp'], ['.avif', 'image/avif'], ['.ico', 'image/x-icon'],
  ['.woff', 'font/woff'], ['.woff2', 'font/woff2'], ['.ttf', 'font/ttf'], ['.otf', 'font/otf'],
  ['.pdf', 'application/pdf'], ['.wasm', 'application/wasm'], ['.mp3', 'audio/mpeg'],
  ['.mp4', 'video/mp4'], ['.webm', 'video/webm'], ['.vtt', 'text/vtt; charset=utf-8']
]);

function send(response, status, value) {
  response.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' });
  response.end(JSON.stringify(value));
}

function createSlideServers({ store, dataDir, configured, slideSqlServiceUrl }) {
  let state = 'idle';
  let lastError = null;

  function update() {
    if (state === 'updating') return;
    state = 'updating';
    lastError = null;
    store.refresh().catch(error => {
      lastError = error instanceof SlideImportError ? error.message : 'Could not publish the downloaded slides.';
      if (!(error instanceof SlideImportError)) console.error('Slide publication failed:', error.code || error.name);
    }).finally(() => { state = 'idle'; });
  }

  async function initialize(seed) {
    if (seed && !await store.read()) await seed.refresh();
    if (configured && !await store.read()) update();
  }

  const control = http.createServer({ requestTimeout: 10000 }, async (request, response) => {
    try {
      if (request.method === 'GET' && request.url === '/healthz') return send(response, 200, { ready: true });
      if (request.method === 'GET' && request.url === '/status') {
        return send(response, 200, { configured, state, active: await store.read(), lastError });
      }
      if (request.method === 'POST' && request.url === '/update') {
        if (!configured) return send(response, 503, { message: 'The slide repository is not configured.' });
        update();
        return send(response, 202, { state });
      }
      return send(response, 404, {});
    } catch (error) {
      console.error('Slide status failed:', error.code || error.name);
      return send(response, 503, { message: 'Could not read the slide catalog.' });
    }
  });

  const viewer = http.createServer({ requestTimeout: 10000 }, async (request, response) => {
    response.setHeader('X-Content-Type-Options', 'nosniff');
    let file;
    try {
      if (request.url === slideSqlRoute) return await slideSql(request, response, slideSqlServiceUrl, send);
      if (!['GET', 'HEAD'].includes(request.method)) return send(response, 404, {});
      const [, directory, revision, ...segments] = request.url.split('?')[0].split('/').map(decodeURIComponent);
      if (directory !== 'revisions' || !revisionPattern.test(revision) ||
          !segments.length || !segments.every(safeSegment)) return send(response, 404, {});
      const pathname = path.join(dataDir, 'revisions', revision, ...segments);
      file = await fs.open(pathname, 'r');
      const stat = await file.stat();
      if (!stat.isFile()) return send(response, 404, {});
      response.writeHead(200, {
        'Content-Type': mediaTypes.get(path.extname(pathname).toLowerCase()) ?? 'application/octet-stream',
        'Content-Length': stat.size,
        'Cache-Control': 'public, max-age=31536000, immutable'
      });
      if (request.method === 'HEAD') return response.end();
      const stream = file.createReadStream();
      file = undefined;
      await pipeline(stream, response);
    } catch (error) {
      if (response.headersSent || response.destroyed) return response.destroy();
      if (['ENOENT', 'ENOTDIR', 'EISDIR'].includes(error.code) || error instanceof URIError) {
        return send(response, 404, {});
      }
      console.error('Slide file request failed:', error.code || error.name);
      return send(response, 503, { message: 'Could not read the slide file.' });
    } finally {
      if (file) await file.close();
    }
  });

  return { control, viewer, initialize };
}

if (require.main === module) {
  const { SLIDES_REPOSITORY_URL: repositoryUrl, SLIDES_REPOSITORY_PATH: repositoryPath,
    SLIDES_LOCAL_SOURCE: localSource, SLIDES_REF: ref = 'main' } = process.env;
  const dataDir = '/var/lib/lecture-slides';
  const configured = !!(repositoryUrl || localSource);
  if (repositoryUrl) {
    const url = new URL(repositoryUrl);
    if (url.protocol !== 'https:' || url.username || url.password) {
      throw new Error('SLIDES_REPOSITORY_URL must be an HTTPS Git URL without credentials.');
    }
  }
  const store = createSlideStore({ repositoryUrl, repositoryPath, ref, dataDir, localSource });
  const { viewer, control, initialize } = createSlideServers({
    store, dataDir, configured, slideSqlServiceUrl: process.env.SLIDE_SQL_SERVICE_URL
  });
  viewer.listen(8090, '0.0.0.0');
  control.listen(8091, '0.0.0.0');
  const seed = repositoryUrl && localSource ? createSlideStore({ dataDir, localSource }) : null;
  initialize(seed).catch(error => console.error('Slide initialization failed:', error.code || error.name));
}

module.exports = { createSlideServers };
