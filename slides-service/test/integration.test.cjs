'use strict';

const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');
const test = require('node:test');
const { createSlideStore } = require('../store.cjs');
const { createSlideServers } = require('../server.cjs');
const { createLabServer } = require(process.env.SLIDES_TEST_LAB || '../../portal/server.cjs');

const firstDeck = { id: '02_Relational_Algebra', title: 'Relational algebra' };
const secondDeck = { id: '01_Introduction', title: 'Introduction' };
const git = (cwd, ...args) => execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8' }).trim();

async function fixture(t) {
  const root = await fs.mkdtemp(path.join(process.env.SLIDES_TEST_TMPDIR || os.tmpdir(), 'lecture-slides-test-'));
  t.after(() => fs.rm(root, { recursive: true, force: true }));
  const repository = path.join(root, 'source');
  const dataDir = path.join(root, 'data');
  const slides = path.join(repository, 'slides');
  await fs.mkdir(path.join(slides, 'assets', 'nested'), { recursive: true });
  git(repository, 'init', '-q', '-b', 'main');
  git(repository, 'config', 'user.email', 'slides-test@example.invalid');
  git(repository, 'config', 'user.name', 'Slides Test');
  for (const { id, title } of [firstDeck, secondDeck]) {
    await fs.mkdir(path.join(slides, id));
    await fs.writeFile(path.join(slides, id, 'index.html'),
      '<link rel="stylesheet" href="../assets/nested/theme.css"><h1>' + title + '</h1>');
  }
  await fs.writeFile(path.join(repository, 'private.txt'), 'outside the publish tree');
  const writeManifest = entries => fs.writeFile(path.join(slides, 'slides.json'), JSON.stringify(entries));
  const asset = path.join(slides, 'assets', 'nested', 'theme.css');
  const commit = message => {
    git(repository, 'add', '--all');
    git(repository, 'commit', '-qm', message);
    return git(repository, 'rev-parse', 'HEAD');
  };
  await fs.writeFile(asset, 'h1 {color: orange}');
  await writeManifest([firstDeck, secondDeck]);
  commit('First slide version');
  return { root, repository, dataDir, slides, asset, writeManifest, commit };
}

async function listen(t, server) {
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => new Promise(resolve => server.close(resolve)));
  return 'http://127.0.0.1:' + server.address().port;
}

async function settled(control) {
  for (let attempt = 0; attempt < 160; attempt++) {
    const state = await fetch(control + '/status').then(response => response.json());
    if (state.state === 'idle') return state;
    await new Promise(resolve => setTimeout(resolve, 50));
  }
  assert.fail('Slide import did not finish');
}

test('One import publishes the catalog and keeps both revisions after an update', async t => {
  const { repository, dataDir, asset, commit } = await fixture(t);
  const options = { repositoryUrl: repository, dataDir, ref: 'main' };
  const store = createSlideStore(options);
  const import1 = store.refresh();
  assert.equal(store.refresh(), import1);
  assert.equal((await import1).outcome, 'updated');
  const first = await store.read();
  assert.deepEqual(first.decks, [firstDeck, secondDeck]);
  assert.deepEqual(await createSlideStore(options).read(), first);
  assert.equal((await store.refresh()).outcome, 'unchanged');
  assert.deepEqual(await store.read(), first);
  await fs.writeFile(asset, 'h1 {color: black}');
  const latest = commit('Different theme');
  assert.deepEqual(await store.refresh(), { outcome: 'updated', revision: latest });
  const current = path.join(dataDir, 'revisions', latest);
  const prior = path.join(dataDir, 'revisions', first.revision);
  assert.equal(await fs.readFile(path.join(current, 'assets/nested/theme.css'), 'utf8'), 'h1 {color: black}');
  assert.equal(await fs.readFile(path.join(prior, 'assets/nested/theme.css'), 'utf8'), 'h1 {color: orange}');
  await assert.rejects(fs.access(path.join(current, 'private.txt')), { code: 'ENOENT' });
});

test('Invalid and unreachable sources leave the last usable catalog in place', async t => {
  const { root, repository, dataDir, slides, writeManifest, commit } = await fixture(t);
  const store = createSlideStore({ repositoryUrl: repository, dataDir, ref: 'main' });
  await store.refresh();
  const active = await store.read();
  await writeManifest([firstDeck, { ...firstDeck, id: firstDeck.id.toLowerCase() }]);
  commit('Duplicate case-insensitive ID');
  await assert.rejects(store.refresh(), /unique folder ID/);
  await writeManifest([{ id: '../private', title: 'Outside' }]);
  commit('Unsafe ID');
  await assert.rejects(store.refresh(), /unique folder ID/);
  await writeManifest([firstDeck]);
  await fs.rm(path.join(slides, firstDeck.id, 'index.html'));
  await fs.writeFile(path.join(slides, firstDeck.id, 'notes.txt'), 'No entry point here');
  commit('Missing page');
  await assert.rejects(store.refresh(), /missing its index.html/);
  if (process.platform !== 'win32') {
    await fs.symlink('../private.txt', path.join(slides, 'outbound.txt'));
    await writeManifest([secondDeck]);
    commit('Symlink outside the published tree');
    await assert.rejects(store.refresh(), /regular files or directories/);
  }
  await fs.rename(repository, path.join(root, 'offline'));
  await assert.rejects(store.refresh(), /Could not read the slide repository/);
  assert.deepEqual(await store.read(), active);
});

test('SQL Lab lists, updates and reports failure, and the viewer serves only revisioned files', async t => {
  const { root, repository, dataDir, asset, commit } = await fixture(t);
  const store = createSlideStore({ repositoryUrl: repository, dataDir, ref: 'main' });
  const servers = createSlideServers({ store, dataDir, configured: true });
  const control = await listen(t, servers.control);
  const viewer = await listen(t, servers.viewer);
  const portal = await listen(t, createLabServer({
    password: 'slides-test-password', dbgatePort: 3000, courseRoot: root, probe: async () => {},
    slidesServiceUrl: control, slidesPort: servers.viewer.address().port
  }));
  const sendUpdate = (origin = portal, body = '{}') => fetch(portal + '/api/slides/update', {
    method: 'POST', headers: { Origin: origin, 'Content-Type': 'application/json' }, body
  });
  const readStatus = () => fetch(portal + '/api/slides').then(result => result.json());
  assert.equal((await fetch(portal + '/api/lab')).status, 200);
  assert.equal((await readStatus()).active, null);
  await servers.initialize();
  await settled(control);
  const active = (await readStatus()).active;
  assert.deepEqual(active.decks, [firstDeck, secondDeck]);
  const base = viewer + '/revisions/' + active.revision;
  assert.match(await fetch(base + '/' + firstDeck.id + '/index.html').then(result => result.text()), /Relational algebra/);
  const css = await fetch(base + '/assets/nested/theme.css');
  assert.match(css.headers.get('content-type'), /text\/css/);
  assert.equal(await css.text(), 'h1 {color: orange}');
  assert.equal((await fetch(viewer + '/update', { method: 'POST' })).status, 404);
  assert.equal((await fetch(base + '/assets%2f..%2f..%2fprivate.txt')).status, 404);
  assert.equal((await sendUpdate(viewer)).status, 403);
  assert.equal((await sendUpdate(portal, '{"repositoryUrl":"ignored"}')).status, 400);
  await fs.writeFile(asset, 'h1 {color: blue}');
  const revision = commit('Update slide theme');
  assert.equal((await sendUpdate()).status, 202);
  assert.equal((await sendUpdate()).status, 202);
  await settled(control);
  assert.equal((await readStatus()).active.revision, revision);
  assert.equal((await fetch(base + '/assets/nested/theme.css')).status, 200);
  await fs.rename(repository, path.join(root, 'offline'));
  assert.equal((await sendUpdate()).status, 202);
  const offline = await settled(control);
  assert.match(offline.lastError, /Could not read the slide repository/);
  assert.equal(offline.active.revision, revision);
  assert.equal((await fetch(portal + '/api/lab')).status, 200);
  await new Promise(resolve => servers.control.close(resolve));
  assert.equal((await fetch(portal + '/api/slides')).status, 503);
  assert.equal((await fetch(portal + '/api/lab')).status, 200);
});
