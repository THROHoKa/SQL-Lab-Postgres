# DemoDatabases PostgreSQL Project

DemoDatabases provides PostgreSQL teaching databases, downloadable SQL exercises, the DbGate client, and interactive SQL Lab quizzes.

## SQL files and exercises

- **Exercises** lists the database exercise sheets whose names end in `_task.sql`. Keep the instructions and expected results in those files so students can check their answers.
- **SQL Files** lists the matching worked solutions with their queries and expected results, together with the other SQL files in each database folder.
- A file name opens its script in DbGate with the database selected. The **Download** button saves the original file.

## SQL display style

- Highlight SQL keywords in blue (`#1760DB`, exposed as `--sql-keyword`) in project-owned SQL displays, including editable lab fragments and slides. Keep the original casing. Identifiers, quoted text, parameters and comments keep the normal code color.
- The lecture material uses the same color in its shared slide theme and records it in its slide design guide.

## Lecture slides

- The PostgreSQL edition lives in `lecture-material/slides/`. Each deck has a stable folder ID in `slides.json`.
- On each affected deck slide, explain PostgreSQL differences from Microsoft SQL Server (T-SQL) with a short English note in smaller gray type at the bottom.
- The Compose slide service publishes bundled slides to its volume. The viewer uses its own local origin at port 8092 by default.
- The update API can republish the bundled folder or refresh a configured PostgreSQL Git source. Failed imports preserve the active revision. See the [startup and update instructions](README.md#lecture-slides-and-updates).
