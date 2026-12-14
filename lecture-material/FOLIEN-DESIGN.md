# Foliendesign für die Datenbankvorlesung

Dieses Dokument gilt für alle englischsprachigen HTML-Foliensätze der Vorlesung. Als Beispiele dienen die bereits umgesetzten Folien „So what is a database?“ und „Advantages of the database compared to ‘storage on paper’“ in Kapitel 1 sowie die Tabellen, Formeln und Rechenschritte in Kapitel 2.

## Farben, Typografie und Layout

- Die TH-Rosenheim-Landingpage ist die visuelle Referenz. Verwende Orange für Akzente und Kapitelstarts, Weiß für Folienflächen, Anthrazit für Text und helle Grau- und Orangetöne für Tabellen, Karten und Hinweise.
- Das verbindliche Styling steht in [`slides/theme.css`](slides/theme.css). `--accent` ist derzeit `#e67812`, `--ink` ist `#252525`. Helle und dunkle Akzentvarianten leiten sich von der Hauptfarbe ab. Ändere Farben, Schriftgrößen und Abstände dort. Alle eingebundenen Foliensätze übernehmen die Änderung beim Neuladen.
- Verwende ein kräftiges Blau (`#1760db`, `--sql-keyword`) für SQL-Schlüsselwörter in Codeblöcken, Inline-Beispielen und editierbaren Abfragen. Diese Farbe gilt auch im PDF. Die Groß- und Kleinschreibung bleibt wie im SQL-Beispiel. Bezeichner, Zeichenketten und Kommentare bleiben in der normalen Codefarbe.
- Nutze die gemeinsame Schrift und das Folienformat **13:9**. Inhaltsfolien haben eine linksbündige, dunkle Überschrift mit einem kurzen orangefarbenen Strich darüber. Halte die Ränder großzügig und die Abstände zwischen vergleichbaren Elementen einheitlich.
- Kürze Fließtext, wenn ein konkretes Beispiel denselben Sachverhalt erklärt. Beschriftungen benennen die Daten, Schritte oder Beziehungen, die man beim Vortrag tatsächlich sehen soll.

## Titelfolien und wiederverwendbare Bausteine

- Die Titelfolie kombiniert einen weißen Logobereich mit einer großen orangefarbenen Fläche für Kurs, Kapitel und Autor. Verwende das lokal eingebundene TH-Rosenheim-SVG unter `slides/assets/th-rosenheim.svg`.
- Das Personenfoto ist optional. Setze es bei Bedarf weich eingeblendet am rechten Rand ein und halte den Bereich hinter dem Kapiteltitel ruhig. Introduction ist das Beispiel für einen Titel ohne Foto.
- **Agenda** (`agenda`). Nutze kleine nummerierte Karten mit klarer Kontur, dunkler Kopfkante, orangefarbener Nummer und kurzer Beschreibung. Die Veranstaltungskarten der Hochschulseite sind die visuelle Referenz.
- **Bildgalerie** (`image-gallery`). Richte Bilder mit gleich hohen Vorschaubereichen nebeneinander aus, gefolgt von kurzen Beschriftungen. Zeige einen Pfeil, wenn die Karte zu einem Bild oder einer Detailseite führt. Verwende `image-gallery__contain` für Diagramme, die vollständig sichtbar sein sollen. Die Standortübersicht der Hochschulseite ist die Referenz.
- **Merksätze und Zusammenfassungen.** Verwende ruhige Hinweisflächen oder nummerierte Karten. Zeige bei einer Zusammenfassung den Begriff, sein Symbol und bei Bedarf ein Mini-Beispiel. Kapitel 2 zeigt das für Projection, Selection, Cross Product und Union.

## Tabellen, Markierungen und Beziehungen

- Verwende echte HTML-Tabellen mit klaren Spaltenköpfen, dezenten Trennlinien und einheitlicher Schrift. Halte Kopfzeilen und Zellwerte einzeilig, indem du Spaltenbreiten und Schriftgröße passend wählst. Prüfe, dass alle Werte vollständig sichtbar sind.
- Unterscheide hervorgehobene Spalten, Zeilen und einzelne Zellen durch abgestufte Orangetöne. Kleine Nummern verknüpfen die Markierungen bei Bedarf mit kurzen Erläuterungen direkt unter der Tabelle. „So what is a database?“ zeigt die Zuordnung von Relation, Attribut, Tupel und Attributwert.
- Setze das vorhandene Datenbanksymbol neben eine klare Beschriftung, wenn es die Zugehörigkeit von Tabellen zu einer Datenbank erklärt. Rahmen und Ausrichtung machen die Zugehörigkeit sichtbar.
- Hebe Primär- und Fremdschlüssel mit konsistenten `PK`- und `FK`-Markierungen hervor. Zeichne Pfeile vom Fremdschlüssel zum referenzierten Schlüssel und ordne die beteiligten Tabellen so an, dass die Verbindung leicht zu verfolgen ist.
- Behalte Beispieldaten, Aufgaben und fachliche Aussagen aus der Vorlage bei. Prüfe bei Rechenbeispielen, ob Prädikat, Zwischenergebnis und Ergebnis zur Aufgabenstellung passen. Nummeriere sichtbare Beispieltupel bei Bedarf durchgehend als \(T_0, T_1, T_2, \ldots\).

## Diagramme, Formeln und Beispiele

- Ersetze ausführliche Kästchendiagramme, gelbe Denkblasen und lange Pfeilketten durch klare Karten, kurze Randhinweise oder direkt beschriftete Verbindungen. Verwende Pfeile für konkrete Abhängigkeiten, Nachrichtenrichtungen oder Rechenschritte.
- Zeige relationale Operationen als **Eingabe → Operation → Ergebnis**. Bei einer Projektion markiere die gewählten Spalten, bei einer Selektion die passenden Zeilen. Beim Kreuzprodukt visualisiere die Paarung jeder Zeile aus der ersten mit jeder Zeile aus der zweiten Relation. Bei gleichwertigen Transformationen zeige die beiden Wege und ihr gemeinsames Ergebnis.
- Setze Formeln im LaTeX-Stil mit gut lesbaren Operatoren und Indizes. Kapitel 2 nutzt lokales MathML. Stelle Relation Schema, Domain Function und Relational Database Schema am selben Beispieldatensatz dar. Ein gemeinsames Beispiel eignet sich auch für „declarative“ gegenüber „procedural“.
- Zeige bei aufeinanderfolgenden Architekturfolien dieselben Symbole, Farben und Bezeichnungen. Für Client und Datenbankserver sowie für Client, Application Server und Datenbankserver eignen sich vergleichbare Diagramme mit einer konkreten Anfrage und Antwort. Zeige beispielsweise SQL und Ergebniszeilen oder HTTP-Anfrage, SQL-Aufruf und die Antwort des Application Servers.
- Blende zusammengehörige Schritte bei entsprechender Folienplanung auf derselben HTML-Folie nacheinander ein. Die Schemaarchitektur ist dafür vorgesehen: Das Diagramm bleibt stehen, und die zugehörigen Tabellenbeispiele erscheinen beim Weiterklicken. Zum Nachlesen sollen die Schritte nachvollziehbar bleiben.
- Verwende vorhandene Bilder, wenn sie fachlich etwas beitragen. Ein Beispiel ist das Porträt von Edgar F. Codd mit der erklärenden Bildunterschrift. Produktlogos für Systemübersichten möglichst aus Hersteller- oder Projektquellen beziehen, ihre Quelle festhalten und die Dateien lokal einbinden.

## Umsetzung und Referenzen

- Starte mit [`slides/_template/index.html`](slides/_template/index.html). Verwende native HTML-Folien mit `<template data-slide>`, das gemeinsame Theme und den gemeinsamen Player. Die [`AGENTS.md`](AGENTS.md) beschreibt den SVG-Export vor der Analyse der PowerPoint-Originale und die Pflege von `slides/slides.json`.
- Prüfe neue Folien im Vortrag und im Skript. Achte besonders bei schmalen Fenstern auf abgeschnittene Werte, Formeln oder Beschriftungen. Alle erforderlichen Dateien sollen über relative Pfade laden. Die statischen Folien lassen sich lokal öffnen und drucken.
- **Kapitel 1** enthält die [Referenz für Datenbanktabellen, Markierungen und Vorteilkarten](slides/01_Introduction/index.html#folie-2). **Kapitel 2** enthält die [Referenz für Formeln und Operatoren](slides/02_Relational_Algebra/index.html#folie-7) sowie ein [Anwendungsbeispiel mit Schlüsseln, Formel und Ergebnis](slides/02_Relational_Algebra/index.html#folie-34). Die konkreten Review-Vorgaben für Kapitel 2 stehen im [Umsetzungsplan](Kapitel-02-Umsetzungsplan.md).
- Kapitel 1 zeigt vergleichbar aufgebaute Architekturfolien für Microsoft SQL Server mit T-SQL und PostgreSQL. Die Systemübersicht unterscheidet objektrelationale, objektorientierte und XML-Datenbanksysteme. Die Datenmodellfolien zeigen ein relationales Modell, ein ER-Modell und einen Key-Value Store.

## Interaktive SQL-Beispiele

Lesende Beispielabfragen sind als editierbare SQL-Übungen mit einer geprüften Ergebnisvorschau eingebunden. Für Darstellung, Reset und Ausführung gilt die [SQL-Stilrichtlinie](SQL-STYLE.md). Das SQL Lab führt die interaktiven Abfragen für die freigegebenen Zoo-Tabellen aus. Beim lokalen Öffnen stehen der Abfragetext und die Vorschautabelle bereit. Der Run-Knopf zeigt an, dass die Ausführung das SQL Lab benötigt.

## PostgreSQL dialect notes

When a slide changes SQL syntax or behavior from Microsoft SQL Server, add an English
`<aside class="dialect-note" aria-label="PostgreSQL and T-SQL difference">` at the end of
its slide article. Explain the specific difference in one or two short sentences. The
shared theme places the note at the bottom in smaller gray type on screen and in print.
