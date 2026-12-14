# Lecture Slides Implementation Plan

> Historical implementation plan from the source SQL Server project. For the PostgreSQL edition, see [Lecture slides and updates](../../../README.md#lecture-slides-and-updates).

> **For agentic workers:** Follow the tasks in order. Run each task's checks before starting the next task. Checkboxes track implementation progress.

**Goal** — List HTML lecture decks in SQL Lab, keep a local copy for offline use, and support updates from both the browser and the host computer.

**Architecture** — A small Compose service imports a configured Git reference and serves the published decks from a named volume. SQL Lab reads the service's catalog and forwards update requests. The browser opens slides on a separate local origin.

**Tech stack** — Docker Compose, Git, Node.js 24, the Node.js test runner, and the existing SQL Lab frontend.

**Spec** — [Agreed scope](#agreed-scope) and [repository contract](#repository-contract).

## Agreed scope

- On the first normal build or startup, import the published slide files automatically. Keep the last published revision across container restarts and rebuilds.
- List decks in manifest order and open each deck's `index.html`. Serve its relative HTML, CSS, JavaScript, and media paths from the same revision.
- Use one update action for the **Update Slides** button and host scripts. Show progress, the active revision, and any update error in SQL Lab. Keep the page and the previous slides available if Git or validation fails.
- Update only the slide content. A slide update uses neither the Docker socket nor a SQL Server connection.
- Use English for project files, documentation, and UI labels.

## Repository contract

The slide source is the separate repository `https://github.com/THROHoKa/THRO-INF-Material`. The published main branch contains the initial deck manifest. Use a temporary local Git fixture for regression testing and the published source for an end-to-end import check.

| Setting | Contract |
| --- | --- |
| `SLIDES_REPOSITORY_URL` | Defaults to `https://github.com/THROHoKa/THRO-INF-Material` in Compose. Set it to an empty value to disable updates from Git. |
| `SLIDES_REF` | Git branch or tag to publish. Default `main`. |
| `SLIDES_PORT` | Host port for viewing slides. Default `8090`, bound to `127.0.0.1`. |
| `slides/slides.json` | Ordered nonempty JSON array of objects with `id` and `title`. IDs use letters, digits, hyphens, and underscores, beginning and ending with a letter or digit. The published IDs are `01_Introduction` and `02_Relational_Algebra`. Uniqueness is checked without regard to case. |
| `slides/<id>/index.html` | Entry point. Relative paths resolve within the published content tree. Preserve the directory structure for nested HTML and shared assets. |

Only listed decks appear in SQL Lab. Keep drafts outside the published `slides/` tree if they should remain private. For a private source, settle how the service gets repository-scoped read access before configuring it.

## Review focus

- Failed access to Git after the first publish leaves the active catalog and its assets readable.
- A broken manifest, unsafe path, or missing deck entry leaves the current revision intact.
- A browser update and a CLI update arriving together share one import.
- Two successive publishes preserve links to the immediately previous revision, including nested assets.
- A lab started before Git is reachable continues serving the home page and quizzes.

---

### Task 1 — Import and publish a Git revision

**Files** — Create `slides-service/store.cjs` and `slides-service/test/integration.test.cjs`.

**Interfaces**

- `createSlideStore({ repositoryUrl, ref, dataDir, gitRunner })` exposes `refresh(): Promise<{ outcome, revision }>` and `read(): Promise<{ revision, updatedAt, decks } | null>`.
- `outcome` is `updated` or `unchanged`. A successful catalog contains the Git commit hash, a UTC publish timestamp, and the ordered manifest entries.

- [ ] Add a test with a temporary local Git fixture. Publish two decks and a nested CSS or image file. Verify manifest order, the resolved commit, and byte-for-byte asset contents.
- [ ] Add tests for an unreachable source, missing `index.html`, duplicate IDs, directory traversal via an ID or symbolic link, and two callers sharing one update. Assert that failed imports keep the prior catalog.
- [ ] Run `node --test slides-service/test/integration.test.cjs` and confirm the new tests fail until the store exists.
- [ ] Implement Git reads with an argument array and a bounded timeout. Use the fixed URL and ref, without submodules. Import to temporary storage in the named volume, validate the manifest and files, and copy only the public content from `slides/`. Publish the revision and replace the active catalog pointer atomically. Retain the active and previous published revisions.
- [ ] Rerun the store tests and verify that a second request for the same commit reports `unchanged` and leaves the publish timestamp intact.

### Task 2 — Serve decks and expose one update action

**Files** — Create `slides-service/server.cjs` and `slides-service/test/integration.test.cjs`. Modify `portal/server.cjs`.

**Interfaces**

- The slides service serves revisioned files at `GET /revisions/<commit>/<path>` on container port `8090`. It exposes `GET /status` and `POST /update` on internal container port `8091`.
- SQL Lab forwards `GET /api/slides` and `POST /api/slides/update` to the internal listener. The status shape is `{ configured, state, active, lastError }`. `state` is `idle` or `updating`; `active` is the catalog from Task 1 or `null`.
- A configured update returns HTTP `202` after starting or joining the import. The status endpoint reports progress and the outcome. An unconfigured update returns HTTP `503`. The POST accepts an empty JSON object and uses the SQL Lab origin check. It takes neither a repository URL nor Git arguments.

- [ ] Add HTTP tests for access to a nested deck asset, appropriate file types, traversal rejection, separate control and document listeners, and an immediate `202` followed by an updated catalog. Verify that updating twice shares one import.
- [ ] Add portal tests for valid and invalid update origins, body validation, a temporary internal outage, and continued access to `/api/lab`. Try opening a first-start lab when no slide revision is available.
- [ ] Run `node --test slides-service/test/integration.test.cjs` and the portal tests. Confirm that the new cases fail before adding the routes.
- [ ] Implement the two listeners and the portal proxy. On service start, schedule an import if configured and no active catalog exists. Use revision-scoped URLs so an update cannot mix old HTML with new assets. Pass sanitized errors to the status UI.
- [ ] Rerun the HTTP tests. Confirm nested assets from the previous revision remain reachable after publication.

### Task 3 — Show the catalog and update state in SQL Lab

**Files** — Modify `portal/public/app.js` and `portal/public/style.css`.

**Interfaces** — Use the two SQL Lab API routes from Task 2 and a slide origin supplied by the lab configuration. Link decks to `/revisions/<commit>/<id>/index.html`.

- [ ] Add a **Lecture slides** section with manifest-ordered links, the short active revision, an **Update Slides** button, and status text announced by a live region.
- [ ] Wire the button to the POST, poll the catalog while an import runs, and refresh the list when it completes. Display a legible state for the first import, a missing configuration, an unchanged revision, and a failed update with an active revision.
- [ ] In a browser, click a deck with relative assets, update to a new revision, simulate a failed import, and verify that the same page still opens the previous deck and a quiz.

### Task 4 — Wire Docker startup and document the host command

**Files** — Create `slides-service/Dockerfile` and modify `compose.yaml` and `README.md`.

- [ ] Build the slide service with Git and Node.js. Mount a dedicated named volume for its content. Publish only the viewer port on loopback and connect SQL Lab to the internal update listener. Make the service available through the existing lab startup path. Give its health check a local readiness probe independent of Git or a successful import.
- [ ] Add README steps for the source URL and ref, an example manifest, and the browser update flow. Document the host calls for the default SQL Lab port:

  ```sh
  curl -X POST http://127.0.0.1:8080/api/slides/update \
    -H "Origin: http://127.0.0.1:8080" \
    -H "Content-Type: application/json" --data '{}'
  curl http://127.0.0.1:8080/api/slides
  ```

  Use the configured `LAB_PORT` if it differs from `8080`. PowerShell users can use `curl.exe` or `Invoke-RestMethod`.

- [ ] Run `docker compose config --quiet`. Confirm that the normal Windows and shell builds start the slide service through the lab dependency.
- [ ] Run the end-to-end test with a source containing the agreed layout. Verify the initial import, browser update, the same update through the host command, and access after restarting with the source unavailable. Confirm the SQL Lab quiz list, existing exercise downloads, and DbGate link still work.
