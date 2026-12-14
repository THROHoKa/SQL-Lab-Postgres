# SQL-Stil für interaktive Vorlesungsfolien

Die Folie [„What’s for dinner, Skye?“](slides/SQL-Test/index.html) ist die Referenz. Sie nutzt eine kurze Abfrage aus der Zoo-Übungsdatenbank und zeigt, wie sich eine kleine Änderung der Query im Ergebnis auswirkt.

## Aufbau

- Gestalte die Folie auf Englisch im [gemeinsamen Foliendesign](FOLIEN-DESIGN.md). Beginne mit einer kurzen Frage als Titel und erläutere darunter in einem Satz, was die Abfrage zeigt.
- Links steht **SQL query**, ein editierbares, mit der Beispielquery vorbelegtes Feld. Die Abfrage soll ungefähr eine halbe Folienbreite einnehmen. Verwende Monospace-Schrift und setze `SELECT`, `FROM`, `JOIN` und `WHERE` so, dass sich der Aufbau gut ablesen lässt.
- Rechts steht **Query result** mit einer Statuszeile und einer Tabelle im bekannten Folienstil. Zeige beim Öffnen ein bis zwei passende Beispielzeilen mit den tatsächlichen Spaltenüberschriften. Kennzeichne sie als **Example result**.
- Unter dem Editor stehen **Run query** und **Reset example**. Ein kurzer **Try it**-Hinweis schlägt eine konkrete Änderung vor. Im Zoo-Beispiel kann man etwa `Skye the Golden Eagle` durch `Atlas the Lion` ersetzen.

## Verhalten

| Aktion | Anzeige |
| --- | --- |
| Folie öffnen | Die voreingestellte Query und das statische Beispielergebnis sind sofort sichtbar. |
| **Run query** oder **Ctrl/⌘ + Enter** | Der aktuelle Editorinhalt wird an das SQL Lab gesendet. Das Live-Ergebnis ersetzt die Beispieltabelle. Bei null Treffern bleiben die Spalten sichtbar. |
| Fehler beim Ausführen | Die Ergebnistabelle wird durch eine verständliche Meldung im Ergebnisbereich ersetzt. Außerhalb des SQL Labs zeigt der Knopf an, dass die Folie im Lab geöffnet werden muss. |
| **Reset example** | Die ursprüngliche Query und die ursprünglichen Beispielzeilen erscheinen wieder. Der Reset löst keine Abfrage aus. |

Bei der Referenzabfrage sind die Spalten `Prey` und `Habitat`. Die zwei Beispielzeilen sind **Flick the Rat Snake · Reptile House** und **Pip the Quail · Bird House**.

## Umsetzung im Foliensatz und im SQL Lab

- Definiere die Startquery im `textarea` und die Beispieltabelle in derselben [HTML-Vorlage](slides/SQL-Test/index.html). Der Reset holt sich die Ergebnistabelle aus dieser Vorlage. Wenn sich die Startquery ändert, aktualisiere und überprüfe die Beispielzeilen mit.
- Die Gestaltung liegt in [`slides/theme.css`](slides/theme.css) unter `sql-demo`. Die [Interaktion](slides/SQL-Test/query.js) verwendet die Datenattribute `data-sql-example`, `data-sql-form`, `data-sql-feedback` und `data-sql-output`. Prüfe neue SQL-Folien im Vortrag und im Skript.
- Die Folie bleibt statisches HTML. Für die Ausführung sendet sie an ihren eigenen Ursprung `POST /api/slide-sql/run` mit `{ "dataset": "zoo", "sql": "…" }`. SQL Lab antwortet mit `columns`, `rows` und optional `truncated` oder bei einem Fehler mit `message`. `rows` enthält Wertearrays in derselben Reihenfolge wie `columns`.
- Die Ausführung erfolgt ausschließlich über das SQL Lab. Der Browser enthält keine Datenbankverbindung und keine lokale SQL-Engine. Teste beim Übernehmen einer Folie die Startvorschau, eine veränderte Abfrage, einen Fehler und den Reset.
