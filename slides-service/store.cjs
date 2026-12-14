'use strict';

const { createHash } = require('node:crypto');
const { execFile } = require('node:child_process');
const fs = require('node:fs/promises');
const path = require('node:path');
const { promisify } = require('node:util');

const revisionPattern = /^(?:[a-f0-9]{40}|[a-f0-9]{64})$/;
const deckIdPattern = /^[A-Za-z0-9](?:[A-Za-z0-9_-]{0,78}[A-Za-z0-9])?$/;
const safeSegment = name => !!name && !name.startsWith('.') && !/[\\/:<>"|?*\x00-\x1f]/.test(name);
const executeGit = promisify(execFile);

class SlideImportError extends Error {}

async function gitRunner(args) {
  try {
    const { stdout } = await executeGit('git', args, {
      timeout: 90000,
      env: { ...process.env, GIT_TERMINAL_PROMPT: '0' },
      windowsHide: true
    });
    return stdout.trim();
  } catch {
    throw new SlideImportError('Could not read the slide repository. Check the URL, branch, and network connection.');
  }
}

async function readManifest(source) {
  const manifest = path.join(source, 'slides.json');
  const stats = await fs.lstat(manifest).catch(error => {
    if (error.code === 'ENOENT') return null;
    throw error;
  });
  if (!stats?.isFile() || stats.size > 256 * 1024) {
    throw new SlideImportError('The repository needs a valid slides/slides.json file.');
  }
  let entries;
  try {
    entries = JSON.parse((await fs.readFile(manifest, 'utf8')).replace(/^\uFEFF/, ''));
  } catch {
    throw new SlideImportError('The slides.json file is not valid JSON.');
  }
  if (!Array.isArray(entries) || !entries.length) {
    throw new SlideImportError('The slides.json file must list at least one deck.');
  }
  const decks = [];
  const ids = new Set();
  for (const entry of entries) {
    if (typeof entry?.id !== 'string' || !deckIdPattern.test(entry.id) ||
        typeof entry.title !== 'string' || !entry.title.trim() || entry.title.length > 200 ||
        ids.has(entry.id.toLowerCase())) {
      throw new SlideImportError('Each slide deck needs a unique folder ID and a title.');
    }
    ids.add(entry.id.toLowerCase());
    const folder = path.join(source, entry.id);
    const folderInfo = await fs.lstat(folder).catch(error => {
      if (error.code === 'ENOENT') return null;
      throw error;
    });
    if (!folderInfo?.isDirectory()) throw new SlideImportError('A slide deck folder is missing or invalid.');
    const entryInfo = await fs.lstat(path.join(folder, 'index.html')).catch(error => {
      if (error.code === 'ENOENT') return null;
      throw error;
    });
    if (!entryInfo?.isFile()) throw new SlideImportError('A slide deck is missing its index.html file.');
    decks.push({ id: entry.id, title: entry.title.trim() });
  }
  return decks;
}

async function copyPublicTree(source, destination) {
  await fs.mkdir(destination);
  for (const entry of await fs.readdir(source, { withFileTypes: true })) {
    if (entry.name.startsWith('.')) continue;
    if (!safeSegment(entry.name) || (!entry.isDirectory() && !entry.isFile())) {
      throw new SlideImportError('Slide files must be regular files or directories.');
    }
    const from = path.join(source, entry.name);
    const to = path.join(destination, entry.name);
    if (entry.isDirectory()) await copyPublicTree(from, to);
    else await fs.copyFile(from, to);
  }
}

async function treeRevision(root) {
  const hash = createHash('sha256');
  async function visit(directory) {
    for (const entry of (await fs.readdir(directory, { withFileTypes: true })).sort((a, b) => a.name < b.name ? -1 : 1)) {
      const file = path.join(directory, entry.name);
      if (entry.isDirectory()) await visit(file);
      else {
        const content = await fs.readFile(file);
        hash.update(JSON.stringify([path.relative(root, file), content.length]));
        hash.update(content);
      }
    }
  }
  await visit(root);
  return hash.digest('hex');
}

function createSlideStore({ repositoryUrl, repositoryPath = 'slides', ref, dataDir, localSource, gitRunner: runGit = gitRunner }) {
  if (!repositoryPath.split('/').every(safeSegment)) throw new Error('Invalid slide repository path.');
  const revisionsDir = path.join(dataDir, 'revisions');
  const pointer = path.join(dataDir, 'active.json');
  let pending;

  async function readPointer() {
    try {
      return JSON.parse(await fs.readFile(pointer, 'utf8'));
    } catch (error) {
      if (error.code === 'ENOENT') return null;
      throw error;
    }
  }

  async function read() {
    return (await readPointer())?.active ?? null;
  }

  async function collectOtherRevisions(revision, previous) {
    for (const entry of await fs.readdir(revisionsDir)) {
      if (revisionPattern.test(entry) && entry !== revision && entry !== previous) {
        await fs.rm(path.join(revisionsDir, entry), { recursive: true, force: true });
      }
    }
  }

  async function publish() {
    if (!repositoryUrl && !localSource) throw new SlideImportError('No slide source is configured.');
    await fs.mkdir(revisionsDir, { recursive: true });
    const stage = await fs.mkdtemp(path.join(dataDir, '.import-'));
    try {
      let source = localSource;
      let revision;
      if (repositoryUrl) {
        const checkout = path.join(stage, 'checkout');
        await runGit(['clone', '--quiet', '--single-branch', '--depth', '1', '--branch', ref, '--', repositoryUrl, checkout]);
        revision = await runGit(['-C', checkout, 'rev-parse', 'HEAD']);
        if (!revisionPattern.test(revision)) throw new SlideImportError('Could not identify the downloaded slide revision.');
        source = checkout;
        for (const segment of repositoryPath.split('/')) {
          source = path.join(source, segment);
          const info = await fs.lstat(source).catch(error => {
            if (error.code !== 'ENOENT') throw error;
          });
          if (!info?.isDirectory()) throw new SlideImportError('The repository needs its configured slides folder.');
        }
      }
      const previous = await readPointer();
      if (revision && previous?.active.revision === revision) return { outcome: 'unchanged', revision };
      const stagedContent = path.join(stage, 'public');
      await copyPublicTree(source, stagedContent);
      const decks = await readManifest(stagedContent);
      revision ??= await treeRevision(stagedContent);
      if (previous?.active.revision === revision) return { outcome: 'unchanged', revision };
      const publishedContent = path.join(revisionsDir, revision);
      try {
        await fs.rename(stagedContent, publishedContent);
      } catch (error) {
        const alreadyPublished = ['EEXIST', 'ENOTEMPTY', 'EPERM'].includes(error.code) &&
          await fs.stat(publishedContent).then(item => item.isDirectory(), () => false);
        if (!alreadyPublished) throw error;
      }

      const active = { revision, updatedAt: new Date().toISOString(), decks };
      const previousRevision = previous?.active.revision ?? null;
      const stagedPointer = path.join(stage, 'active.json');
      await fs.writeFile(stagedPointer, JSON.stringify({ active, previousRevision }));
      await fs.rename(stagedPointer, pointer);
      await collectOtherRevisions(revision, previousRevision).catch(() => {});
      return { outcome: 'updated', revision };
    } finally {
      await fs.rm(stage, { recursive: true, force: true }).catch(() => {});
    }
  }

  function refresh() {
    if (!pending) pending = publish().finally(() => { pending = undefined; });
    return pending;
  }

  return { read, refresh };
}

module.exports = { createSlideStore, revisionPattern, safeSegment, SlideImportError };
