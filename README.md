# DemoDatabases PostgreSQL

SQL Lab provides PostgreSQL teaching databases, downloadable exercises and solutions,
interactive quizzes, the DbGate SQL editor, and the PostgreSQL edition of the lecture slides.

## Start the lab

| Host | Run from the project directory |
| --- | --- |
| Windows PowerShell | `.\build.ps1` |
| macOS or Linux | `bash ./build.sh` |

On Windows, if your execution policy requires it, use
`powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\build.ps1`.
The Windows installer checks WSL 2 and Docker Desktop. Finish any requested Windows
restart or Docker Desktop setup before running it again. On macOS and Linux, the
shell installer checks Docker and Docker Compose. Use `.\build.ps1 -CheckOnly`
or `bash ./build.sh --check` to check prerequisites without starting the lab.

The initial build starts PostgreSQL 17 and loads Addresses, AdvancedSqlSlides,
Animals, BikeStore, Flights, Movies, Students, and Zoo. It generates an `.env`
file for the local passwords. Keep that file with the installation and outside
version control.

| Service | Default address |
| --- | --- |
| SQL Lab | [http://127.0.0.1:8082](http://127.0.0.1:8082) |
| DbGate | [http://127.0.0.1:3002](http://127.0.0.1:3002) |
| Slide viewer | [http://127.0.0.1:8092](http://127.0.0.1:8092) |
| PostgreSQL | `127.0.0.1:15432` |

Change `LAB_PORT`, `DBGATE_PORT`, `SLIDES_PORT`, or `SQL_PORT` in `.env` and
rerun the build if a port is already in use.

## Work through the examples

- **Exercises** lists the `_task.sql` files. Each contains the prompts and expected
  results. **SQL Files** contains the corresponding worked solutions and setup scripts.
  Open a filename in DbGate or download it.
- **Quizzes** ask for one query fragment at a time. The lab checks the returned
  rows on PostgreSQL using its quiz role. Quiz progress is stored in your browser.
- **Lecture slides** opens the PostgreSQL lecture decks. In a live query demo,
  edit the supplied SELECT and use **Run query** to see actual rows. Trigger demos
  run a fixed example and restore the data automatically.

For a desktop PostgreSQL client, connect to host `127.0.0.1`, port `15432`, with
user `postgres` and the value of `DEMO_SQL_PASSWORD` in your local `.env`. Select
the database in the connection. The names are lowercase, for example `bikestore`
or `students`. Run `SELECT current_database();` to check the selected database.
SQL Lab's built-in DbGate connection uses the local database administrator so
students can run the course's DDL and DML exercises. DbGate is available without a second sign-in on the local loopback port.

## Stop, resume, or reset

Run `docker compose stop` from the project directory. The regular build resumes
the lab and keeps completed imports and their data. If a first import fails, fix
the cause and rerun the build. To reset one dataset, select its database and
explicitly run its matching setup file. The setup replaces its demo tables and
their contents. Rerun the build afterward to refresh quiz and slide permissions.
The historical flight and food-web exercise fixtures named `DB-Exercise14-KH-*.sql`
belong in separate scratch databases.

The loader discovers same-named folders and setup files, for example
`Library/Library.sql`, and converts the folder name to a lowercase database name.
SQL task and solution files assume you have already connected to that database.

## Lecture slides and updates

The bundled `lecture-material/slides/` directory is the default source and is
available offline. **Update Slides** republishes the local files, or downloads from
a configured PostgreSQL slide repository. The active revision remains available
if the update fails. Each deck uses a stable folder ID and is registered in the
ordered `lecture-material/slides/slides.json` manifest.

To update from your own Git repository, set `SLIDES_REPOSITORY_URL` to its HTTPS
URL. Set `SLIDES_REF` to a branch if it differs from `main` and
`SLIDES_REPOSITORY_PATH` to the deck folder if it differs from
`lecture-material/slides`. A separate slides-only checkout can use `slides`.
The slide volume stores published revisions. The viewer runs on a separate local
origin. To update programmatically, send a JSON POST to `/api/slides/update` on
the SQL Lab origin with that same origin as the `Origin` header, then check
`GET /api/slides` for the revision and any update error.

The bundled edition was derived from [THRO-INF-Material](https://github.com/THROHoKa/THRO-INF-Material)
at revision `602a4c18e4f3afb34d0b23c940568e2deaa0beba`. Keep PostgreSQL examples
in the adapted copy. Use the shared `dialect-note` style for an English note at
the bottom of every slide with a dialect-specific change.

## Data sources

The BikeStore setup includes the original attribution to SQL Server Tutorial.
Movies retains the original lecture examples and includes an IMDb-derived
selection. Information courtesy of IMDb (https://www.imdb.com). Used with
permission. [IMDb dataset documentation](https://developer.imdb.com/non-commercial-datasets/)
