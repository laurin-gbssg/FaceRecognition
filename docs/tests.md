# Testprotokoll

Alle Lab-Läufe sind offen. Die folgenden Sollwerte sind Vorschläge für die Vorbereitung. Bestätigt vor dem Lauf das Bild, den konkreten Dateinamen und das Soll. Haltet pro Lauf den getesteten Commit mit `git rev-parse HEAD` fest. Für eine identische Bilddatei könnt ihr einen SHA-256-Prüfwert ergänzen.

## End-to-End-Fälle im Learner Lab

| Test-ID und Zweck | Bildvorschlag und Nutzung | Soll |
|---|---|---|
| E2E-01 · Einzelporträt | `Porträt Test.jpg`. Offizielles Porträt von Barack Obama, Pete Souza, US-Bundeswerk gemäss Dateibeschreibung. [Bildquelle und Nutzungsangaben](https://commons.wikimedia.org/wiki/File:President_Barack_Obama.jpg) | Treffer Barack Obama, Name und `MatchConfidence` in Konsole und Lambda-Log, zugehöriges vollständiges JSON. Kein exakter Konfidenzwert vorgegeben. |
| E2E-02 · Nulltreffer | `Ohne Gesichter.png`. Für den Durchstich von Codex erzeugtes einfarbiges PNG (80 × 80 Pixel), frei für die Projektprüfung verwendbar. | Erfolgreiche Analyse, leere `CelebrityFaces`, klare Nulltreffer-Meldung und lesbares JSON. |
| E2E-03 · Mehrere Treffer | `Zwei Persönlichkeiten.jpg`. Offizielles Porträt von Barack Obama und Joe Biden, Chuck Kennedy, US-Bundeswerk gemäss Dateibeschreibung. [Bildquelle und Nutzungsangaben](https://commons.wikimedia.org/wiki/File:Official_portrait_of_President_Obama_and_Vice_President_Biden_2012.jpg) | Beide Namen mit `MatchConfidence` in Konsole und Lambda-Log sowie dazugehöriges JSON. Reihenfolge und genaue Werte sind offen. |
| E2E-04 · Zweites Einzelporträt | `Jeff Bezos.jpg`. Ausschnitt eines offiziellen Fotos von Tim D. Godbee, US-Bundeswerk gemäss Dateibeschreibung. [Bildquelle und Nutzungsangaben](https://commons.wikimedia.org/wiki/File:Amazon_CEO_and_founder_Jeff_Bezos_in_Seattle,_March_3,_2016.JPG) | Treffer Jeff Bezos mit `MatchConfidence`, gültiges vollständiges JSON und gleichlautender Lambda-Log. |
| E2E-05 · Zweites Gruppenbild | `Bezos und Sánchez.jpg`. Foto von Andrew Parsons / No 10 Downing Street, vorhandener Ausschnitt gemäss Commons, für diesen Lauf unverändert. [Bildquelle](https://commons.wikimedia.org/wiki/File:Lauren_S%C3%A1nchez_and_Jeff_Bezos.jpg) · [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) | Treffer Jeff Bezos und Lauren Sánchez mit `MatchConfidence` und vollständigem JSON. Varianten wie «Lauren Sánchez Bezos» sind zulässig. |

Die Bilder gehören für den Test in `images-local/` oder in einen angegebenen lokalen Pfad. Setzt die tatsächlich verwendete Datei in den Befehl ein. Rekognition akzeptiert JPEG und PNG und begrenzt Grösse und Auflösung. [AWS – Bildgrenzen](https://docs.aws.amazon.com/rekognition/latest/dg/limits.html)

### Protokoll je tatsächlichem Lauf

Kopiert die Tabelle pro Lauf. Legt den zugeschnittenen Screenshot beispielsweise in `docs/nachweise/` ab und verlinkt ihn relativ von dieser Seite. Haltet bei einer Wiederholung den alten Eintrag und ergänzt den neuen Lauf separat.

| Feld | Eintrag |
|---|---|
| Test-ID und Zweck | Offen |
| Rahmen | Testperson, Datum, Uhrzeit mit Zeitzone, Commit, Region, Besonderheiten |
| Eingabe und Ablauf | Datei, Quelle und Nutzungshinweis, ausgeführter Befehl, Lauf-ID oder S3-Schlüssel |
| Soll | Vor dem Lauf festgehaltene Treffer oder Verhalten, erwartetes JSON |
| Ist | Namen und beobachtete Werte, Nulltreffer oder Fehler, tatsächlicher JSON-Pfad und gegebenenfalls Exitcode |
| Nachweis | Relativ verlinkter Screenshot aus diesem Lauf und kurze Erklärung der sichtbaren Ausgabe. Bei Bedarf zweites Bild aus S3 oder CloudWatch mit demselben Schlüssel. |
| Ergebnis und Fazit | Offen bis zum Soll-Ist-Vergleich. Danach Status, Begründung und Massnahme festhalten. |

Zeigt wenn möglich Befehl, Lauf-ID und Ergebnis im selben lesbaren Screenshot. Entfernt Zugangsdaten und andere sensible Angaben vor dem Commit. Festgestellte Fehler gehören zusammen mit der tatsächlich beobachteten Meldung ins Protokoll.

## Inbetriebnahme, Rechte und Wiederholung

| ID | Prüfung | Festzuhaltender Nachweis | Status |
|---|---|---|---|
| LAB-01 | Erster Durchstich aus Linux mit `--mode smoke` und leerer Lambda-Funktion | Commit, Init-Ausgabe, Testaufruf, Upload-Schlüssel und passender CloudWatch-Eintrag mit `DURCHSTICH` | Offen |
| LAB-02 | Init im Analysemodus, danach Wiederholung mit derselben Konfiguration | Beide Befehle, Status, physische Komponentennamen und Ressourcenstand vor und nach der Wiederholung | Offen |
| LAB-03 | Zwei Analyse-Tests mit derselben lokalen Datei | Identische Eingabe, zwei Lauf-IDs, zwei Ergebnisobjekte, beide Ausgaben. Die Testläufe beispielsweise mit E2E-01 und einem separat protokollierten Wiederholungslauf verknüpfen. | Offen |
| LAB-04 | Geänderte Namen und Pfade mit Leerzeichen | Konfigurationsvarianten, tatsächliche neue Komponentennamen, Bilder- oder Konfigurationspfad mit Leerzeichen und erfolgreich zugeordnetes Ergebnis | Offen |
| LAB-05 | Unabhängige Inbetriebnahme ab frischem Checkout | Testperson ausserhalb der Autorenschaft von README und Init, befolgte Schritte ohne mündliche Ergänzungen, Stolperstellen, Korrektur und Wiederholung | Offen |
| LAB-06 | Rechte, Trigger und Analyseantwort | Region, Runtime, effektive Rolle, Lambda-Ressourcenrichtlinie, In-Bucket-Notification, private Buckets, tatsächliches JSON und Logs mit Bezug zum Upload | Offen |

## Lokale Prüfungen

Die lokale Prüfung verwendet Ersatzantworten für AWS und Testdaten. Sie weist Programmverhalten im lokalen Lauf nach. Die Lab-Läufe werden in den Tabellen oben erfasst.

| Datum | Lokal ausgeführte Prüfung | Ergebnis |
|---|---|---|
| 09.12.2026 | Node-Syntax und Lambda mit ersetzten SDK-Clients | Mehrere Records, Upload ohne Präfix, Schlüssel mit Leerzeichen, Umlaut und Pluszeichen, vollständige fachliche JSON-Felder, Treffer, Nulltreffer, Duplikat und Teilfehler bestanden. Der separate Durchstich-Handler protokolliert Bucket und dekodierten Schlüssel. |
| 09.12.2026 | Python-Syntax und Skriptläufe mit ersetzten AWS-Antworten | Neuanlage, Wiederholung ohne Änderungen, Fortsetzung nach Stackfehler, Namenskonflikt, Auswahl des Handlers, Polling der Loggruppe beim Durchstich und Zuordnung zum exakten Upload bestanden. Analyseprüfungen mit eindeutigen Ergebnissen, Pfaden mit Leerzeichen, ungültiger Antwort, Zugriffsfehler und Timeout bestanden. |
| 09.12.2026 | Statische Dateiprüfung | Die JSON-Vorlage und das SVG sind parsebar. Relative Markdown-Links zeigen auf vorhandene Dateien. Die Stack-Vorlage reserviert den Trigger für den In-Bucket und blockiert öffentlichen Zugriff auf beide Buckets. |
| 09.12.2026 | Git-Ausnahmen und A4-Ansicht | Git ignoriert lokale Konfiguration, Bilder, Resultate, AWS-Dateien, `node_modules` und ZIP-Pakete. Das Diagramm wurde in einer lokalen A4-Ansicht bei 180 mm Breite auf Lesbarkeit und Kontrast geprüft. Die Kontrolle im Git-Repository und die A4-Ansicht der späteren Test-Screenshots sind offen. |
