# DemoDatabases PostgreSQL

These PostgreSQL projects are teaching examples. Give each new database its own folder, following the layout of the existing projects. Use German in chat with the project owner. Write project files and deliverable text in English, including documentation, teaching material, SQL identifiers, comments, and descriptive sample values. Keep proper names and original film and product titles as recorded.

## Setup and sample data

- Keep each project self-contained. Run its single setup script before its query files. For BikeStores, run BikeStore.sql.
- For new projects, put the table definitions and demo inserts in one setup script. Make it safe to rerun as a demo reset by dropping existing tables in dependency order, recreating them, and loading the data again. Keep foreign keys, composite keys, and nullability consistent with the modeled relationships.
- Include both matching and missing relationships so LEFT JOIN examples show the difference between a match, a NULL value, and a missing row. Use positive cases for relational division as well as examples that intentionally return no rows.
- Preserve the original four Movies lecture examples. Preserve the existing customer IDs in the reduced BikeStores dataset so orders and order lines retain their correct references.

## Teaching queries

- In `Basic SQL Queries.sql`, start with a few single-table SELECTs that demonstrate simple string or numeric expressions. Follow with two-source joins, three-source joins, and a self-join where it fits. Select readable columns for join results. Show keys when the exercise is about the key itself.
- In `Advanced SQL Queries.sql`, cover single-table grouping, aggregation over joins, nested aggregation, and LEFT JOIN. Use recursive CTEs where the schema has a useful hierarchy or graph. The existing recursion examples are the BikeStores employee hierarchy and the Zoo predator–prey graph.
- For relational division, use two EXCEPT operations. Put the required values directly in a VALUES expression when it makes the set operation easier to see. Use the existing `Divisions SQL.sql` files in BikeStores, Students, and Movies. Use `Division SQL Queries.sql` and `Division SQL Queries_task.sql` for the Addresses and Zoo division exercises. Keep the Zoo recursion exercise in `Recursion SQL Queries.sql` and `Recursion SQL Queries_task.sql`.
- Keep the solution in the original query file. Add an English exercise prompt as a comment above each query and the expected demo result as comments below it. Pair each solution file with a file whose name ends in `_task.sql`. Keep the same exercise prompts and order in the task file. Provide space to write SQL and put the full expected demo result in comments directly below each exercise. Keep solution queries in the worked solution file. Setup, load, and drop scripts are outside this exercise pairing.
- Verify that the queries run against the intended demo data and show the cases described in the prompts. Verify the solutions on PostgreSQL and state which checks ran.
## DbGate browser lab

- Keep the installer in build.ps1, build.sh, compose.yaml, and scripts/. Database folders are discovered by their same-named setup files.
- Connect to the intended PostgreSQL database before opening a script. Task files contain prompts and expected results without solution queries.
- Keep local .env credentials outside version control. Preserve the installer skill in .agents.
- The portal service hosts the student start page and SQL-fragment quizzes. Grade live SQL results using the read-only quiz login.

## Docker builds on the project owner's Windows computer

Use the available local Windows Docker Desktop or Linux/macOS Compose workflow to verify changes. If the Windows installer needs user interaction, provide the full copyable command below and record whether it was run before reporting Windows verification.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File 'C:\Users\hoka416\LRZ Sync+Share\( Home )\0__DB-INF\DemoDatabases-PotgreS\build.ps1'
```

## PostgreSQL lecture notes

Place a concise English note on each slide whose syntax or behavior changes from Microsoft SQL Server. Use the shared dialect-note class to position smaller gray text at the bottom of the slide.
