# Testprotokoll

Die realen Lab-Läufe sind unten mit Soll-Ist-Vergleich und Nachweisen dokumentiert. Für weitere Gruppenläufe werden Bild, Dateiname und Soll vor dem Lauf festgehalten. Haltet pro Lauf den getesteten Commit mit `git rev-parse HEAD` fest. Ein SHA-256-Prüfwert belegt dieselbe Eingabedatei bei Wiederholungen.

## End-to-End-Fälle im Learner Lab

| Test-ID und Zweck | Bildvorschlag und Nutzung | Soll |
|---|---|---|
| E2E-01 · Einzelporträt | `Porträt Test.jpg`. Offizielles Porträt von Barack Obama, Pete Souza, US-Bundeswerk gemäss Dateibeschreibung. [Bildquelle und Nutzungsangaben](https://commons.wikimedia.org/wiki/File:President_Barack_Obama.jpg) | Treffer Barack Obama, Name und `MatchConfidence` in Konsole und Lambda-Log, zugehöriges vollständiges JSON. Kein exakter Konfidenzwert vorgegeben. |
| E2E-02 · Nulltreffer | `Ohne Gesichter.png`. Für den Durchstich von Codex erzeugtes einfarbiges PNG (80 × 80 Pixel), frei für die Projektprüfung verwendbar. | Erfolgreiche Analyse, leere `CelebrityFaces`, klare Nulltreffer-Meldung und lesbares JSON. |
| E2E-03 · Mehrere Treffer | `Zwei Persönlichkeiten.jpg`. Offizielles Porträt von Barack Obama und Joe Biden, Chuck Kennedy, US-Bundeswerk gemäss Dateibeschreibung. [Bildquelle und Nutzungsangaben](https://commons.wikimedia.org/wiki/File:Official_portrait_of_President_Obama_and_Vice_President_Biden_2012.jpg) | Beide Namen mit `MatchConfidence` in Konsole und Lambda-Log sowie dazugehöriges JSON. Reihenfolge und genaue Werte sind offen. |
| E2E-04 · Zweites Einzelporträt | `Jeff Bezos.jpg`. Ausschnitt eines offiziellen Fotos von Tim D. Godbee, US-Bundeswerk gemäss Dateibeschreibung. [Bildquelle und Nutzungsangaben](https://commons.wikimedia.org/wiki/File:Amazon_CEO_and_founder_Jeff_Bezos_in_Seattle,_March_3,_2016.JPG) | Treffer Jeff Bezos mit `MatchConfidence`, gültiges vollständiges JSON und gleichlautender Lambda-Log. |
| E2E-05 · Zweites Gruppenbild | `Bezos und Sánchez.jpg`. Foto von Andrew Parsons / No 10 Downing Street, vorhandener Ausschnitt gemäss Commons, für diesen Lauf unverändert. [Bildquelle](https://commons.wikimedia.org/wiki/File:Lauren_S%C3%A1nchez_and_Jeff_Bezos.jpg) · [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) | Treffer Jeff Bezos und Lauren Sánchez mit `MatchConfidence` und vollständigem JSON. Varianten wie «Lauren Sánchez Bezos» sind zulässig. |
| E2E-06 · Einzelporträt im frischen Stack | `Jeff Bezos Einzelporträt.jpg`. Offizielles Foto von Adrian Cadiz, verwendeter Ausschnitt aus Commons, US-Bundeswerk gemäss Dateibeschreibung. [Bildquelle und Nutzungsangaben](https://commons.wikimedia.org/wiki/File:Secretary_of_Defense_Ash_Carter_meets_with_Jeff_Bezos%2C_May_5%2C_2016_%281%29_%28cropped%29.jpg) | Ausschliesslich Jeff Bezos mit `MatchConfidence` und vollständigem JSON. |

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
| LAB-01 | Erster Durchstich aus Linux und minimale Lambda-Funktion | [Durchstichprotokoll](nachweise/durchstich.md) mit Commit, Init-Ausgabe, Testaufruf, Upload-Schlüssel und passendem CloudWatch-Eintrag | Technischer Durchstich im Lab bestanden |
| LAB-02 | Init im Analysemodus und Wiederholung mit derselben Konfiguration | [Aktualisierung](nachweise/backend-init.txt) und [unveränderter Wiederholungslauf](nachweise/analysis-init-repeat.txt) mit denselben Komponentennamen | Bestanden |
| LAB-03 | Zwei Analyse-Tests mit derselben lokalen Datei | [Ausgangslauf](nachweise/e2e-01.txt) und [Wiederholung](nachweise/e2e-01-repeat.txt) mit verschiedenen Lauf-IDs und neuen Ergebnisobjekten | Technisch bestanden. Fachliche Fehlzuordnung dokumentiert. |
| LAB-04 | Geänderte Namen und Pfade mit Leerzeichen | [Neuanlage](nachweise/renamed-init.txt), [Wiederholung](nachweise/renamed-init-repeat.txt) und [Foto-Upload vom frischen Checkout](nachweise/e2e-06.txt) | Bestanden. Der neue Stack und beide Buckets tragen die neuen Namen. Der Ergebnispfad gehört zum Testbild mit Leerzeichen. |
| LAB-05 | Unabhängige Inbetriebnahme ab frischem Checkout | Frischer GitHub-Checkout und Lab-Neuanlage durch Codex geprüft. Eine unabhängige menschliche Probe nach README steht aus. | Gruppenprobe offen |
| LAB-06 | Rechte, Trigger und Analyseantwort | [Ressourcenkontrolle](nachweise/ressourcen.md), reale E2E-Logs und die zugeordneten vollständigen JSON-Antworten unten | Technischer Check im Lab bestanden |

## Lokale Prüfungen

Die lokale Prüfung verwendet Ersatzantworten für AWS und Testdaten. Sie weist Programmverhalten im lokalen Lauf nach. Die Lab-Läufe werden in den Tabellen oben erfasst.

| Datum | Lokal ausgeführte Prüfung | Ergebnis |
|---|---|---|
| 09.12.2026 | Node-Syntax und Lambda mit ersetzten SDK-Clients | Mehrere Records, Upload ohne Präfix, Schlüssel mit Leerzeichen, Umlaut und Pluszeichen, vollständige fachliche JSON-Felder, Treffer, Nulltreffer, Duplikat und Teilfehler bestanden. Der separate Durchstich-Handler protokolliert Bucket und dekodierten Schlüssel. |
| 09.12.2026 | Python-Syntax und Skriptläufe mit ersetzten AWS-Antworten | Neuanlage, Wiederholung ohne Änderungen, Fortsetzung nach Stackfehler, Namenskonflikt, Auswahl des Handlers, Polling der Loggruppe beim Durchstich und Zuordnung zum exakten Upload bestanden. Analyseprüfungen mit eindeutigen Ergebnissen, Pfaden mit Leerzeichen, ungültiger Antwort, Zugriffsfehler und Timeout bestanden. |
| 09.12.2026 | Statische Dateiprüfung | Die JSON-Vorlage und das SVG sind parsebar. Relative Markdown-Links zeigen auf vorhandene Dateien. Die Stack-Vorlage reserviert den Trigger für den In-Bucket und blockiert öffentlichen Zugriff auf beide Buckets. |
| 09.12.2026 | Git-Ausnahmen und A4-Ansicht | Git ignoriert lokale Konfiguration, Bilder, Resultate, AWS-Dateien, `node_modules` und ZIP-Pakete. Das Diagramm wurde in einer lokalen A4-Ansicht bei 180 mm Breite auf Lesbarkeit und Kontrast geprüft. Die Kontrolle im Git-Repository und die A4-Ansicht der späteren Test-Screenshots sind offen. |

## Reale Läufe im Learner Lab

Technische Ausführung durch Codex auf Wunsch der Gruppe in Ubuntu (WSL). Die Zeiten und Commits stammen aus dem jeweiligen Lauf. Die verlinkten Screenshots zeigen die aufgezeichneten CLI-Ausgaben. Das lokale Pfadpräfix ist ersetzt. Zu jedem Lauf ist das heruntergeladene JSON verlinkt.

### BACKEND-IMAGE – Vorprüfung der Lambda-Analyse

- Codex · 2026-12-09T09:46:43+01:00 (Europe/Zurich) · `e6b92a9` · `us-east-1`.
- Eingabe `Porträt Test.jpg` · SHA-256 `744dd848fbb0584229169e01c4944664957c62495fb9e8af514a088ebca43e19`.
- Soll ist **Barack Obama**. Das zugehörige vollständige JSON muss lesbar sein.
- Ist ist **Rob Nabors (100.00 %)**. JSON vorhanden, Exitcode `0`, 0 unerkannte Gesichter.
- Upload-Schlüssel im Test und in CloudWatch `uploads/1366a4cd0f8a4a048b1710cbe8497665/Porträt Test.jpg`. Ergebnisobjekt `s3://gbs-fr-smoke-2db6366529-out/results/e70e45aeb91e848ac7625ee9e90e8b195eb5c93408f8759ff7c5e13f66a1ba4b.json`.
- Fachlich fehlgeschlagen. Die erste technische Vorprüfung erzeugte vollständiges JSON. Die Zuordnung zum Namen Rob Nabors weicht vom Bild ab. Der Client war die zu diesem Zeitpunkt lokale Entwurfsfassung des Testskripts.

![Screenshot von BACKEND-IMAGE mit Aufruf, Lauf-ID, Ergebnis und Exitcode](nachweise/backend-image.png)

[CLI-Text mit ausgeführtem Befehl](nachweise/backend-image.txt) · [Vollständiges Ergebnis-JSON](nachweise/backend-image.json)

### E2E-01 – Einzelporträt

- Codex · 2026-12-09T09:48:47+01:00 (Europe/Zurich) · `30c5907` · `us-east-1`.
- Eingabe `Porträt Test.jpg` · SHA-256 `744dd848fbb0584229169e01c4944664957c62495fb9e8af514a088ebca43e19`.
- Soll ist **Barack Obama**. Das zugehörige vollständige JSON muss lesbar sein.
- Ist ist **Rob Nabors (100.00 %)**. JSON vorhanden, Exitcode `0`, 0 unerkannte Gesichter.
- Upload-Schlüssel im Test und in CloudWatch `uploads/0df2558973ab4faa905dd2884fdd0bb8/Porträt Test.jpg`. Ergebnisobjekt `s3://gbs-fr-smoke-2db6366529-out/results/d1fb7140b41c159a11a4dfafe636bcbc38001cfdf0b57ab428f8c371b92997f9.json`.
- Fachlich fehlgeschlagen. Das erwartete Porträt wurde als Rob Nabors eingestuft. Die Anwendung übernimmt das von AWS gelieferte Ergebnis samt Konfidenz.

![Screenshot von E2E-01 mit Aufruf, Lauf-ID, Ergebnis und Exitcode](nachweise/e2e-01.png)

[CLI-Text mit ausgeführtem Befehl](nachweise/e2e-01.txt) · [Vollständiges Ergebnis-JSON](nachweise/e2e-01.json)

### E2E-02 – Erfolgreiche Analyse ohne Treffer

- Codex · 2026-12-09T09:49:01+01:00 (Europe/Zurich) · `30c5907` · `us-east-1`.
- Eingabe `Ohne Gesichter.png` · SHA-256 `7ba49ef54945904de0dfdcc9a6ba67fc362f6665a7026dfe51a33d3f9c4e945b`.
- Soll ist **Leere Trefferliste**. Das zugehörige vollständige JSON muss lesbar sein.
- Ist ist **Keine bekannten Persönlichkeiten erkannt**. JSON vorhanden, Exitcode `0`, 0 unerkannte Gesichter.
- Upload-Schlüssel im Test und in CloudWatch `uploads/1ebc1d0b4436481db2447c18432a14b3/Ohne Gesichter.png`. Ergebnisobjekt `s3://gbs-fr-smoke-2db6366529-out/results/d2885316de841145adec4fbd89cad03f21fe2e8793cfb9c49b2e1d76d97ada9c.json`.
- Bestanden. Das erwartete leere Trefferfeld kam als lesbares JSON zurück und die Konsole meldete ausdrücklich eine erfolgreiche Analyse ohne Treffer.

![Screenshot von E2E-02 mit Aufruf, Lauf-ID, Ergebnis und Exitcode](nachweise/e2e-02.png)

[CLI-Text mit ausgeführtem Befehl](nachweise/e2e-02.txt) · [Vollständiges Ergebnis-JSON](nachweise/e2e-02.json)

### E2E-03 – Mehrere Gesichter auf dem offiziellen Porträt

- Codex · 2026-12-09T09:49:10+01:00 (Europe/Zurich) · `30c5907` · `us-east-1`.
- Eingabe `Zwei Persönlichkeiten.jpg` · SHA-256 `36f5523f9c2ae301f0f2ce6a528adbd4a8a159d7d17f3e18eb77c7ae349c812b`.
- Soll ist **Barack Obama und Joe Biden**. Das zugehörige vollständige JSON muss lesbar sein.
- Ist ist **Rob Nabors (100.00 %), Joe Biden (100.00 %)**. JSON vorhanden, Exitcode `0`, 0 unerkannte Gesichter.
- Upload-Schlüssel im Test und in CloudWatch `uploads/5cd3410c9dfd4d438e2a2de3cd4e9680/Zwei Persönlichkeiten.jpg`. Ergebnisobjekt `s3://gbs-fr-smoke-2db6366529-out/results/b593b27b01d2d19a3bb9d867c88a0e0c35900b8ce2f9f7f8dcebe67b3d3736e6.json`.
- Fachlich teilweise bestanden. Joe Biden wurde erkannt. Für Barack Obama erschien erneut Rob Nabors. Beide Einträge wurden korrekt aus der AWS-Antwort übernommen.

![Screenshot von E2E-03 mit Aufruf, Lauf-ID, Ergebnis und Exitcode](nachweise/e2e-03.png)

[CLI-Text mit ausgeführtem Befehl](nachweise/e2e-03.txt) · [Vollständiges Ergebnis-JSON](nachweise/e2e-03.json)

### E2E-01-REPEAT – Wiederholung mit derselben lokalen Datei

- Codex · 2026-12-09T09:49:23+01:00 (Europe/Zurich) · `30c5907` · `us-east-1`.
- Eingabe `Porträt Test.jpg` · SHA-256 `744dd848fbb0584229169e01c4944664957c62495fb9e8af514a088ebca43e19`.
- Soll ist **Barack Obama und ein eigener neuer Ergebnisschlüssel**. Das zugehörige vollständige JSON muss lesbar sein.
- Ist ist **Rob Nabors (100.00 %)**. JSON vorhanden, Exitcode `0`, 0 unerkannte Gesichter.
- Upload-Schlüssel im Test und in CloudWatch `uploads/861bae128322452d867e106cb0a56c6f/Porträt Test.jpg`. Ergebnisobjekt `s3://gbs-fr-smoke-2db6366529-out/results/1bedab890898212a2f51e6ad8bcf3b4de128a3b110e5a37a3da36d81dcd39f3d.json`.
- Technische Wiederholung bestanden. Die gleiche Datei erhielt je einen anderen Upload- und Ergebnisschlüssel. Die fachliche Fehlzuordnung wiederholte sich.

![Screenshot von E2E-01-REPEAT mit Aufruf, Lauf-ID, Ergebnis und Exitcode](nachweise/e2e-01-repeat.png)

[CLI-Text mit ausgeführtem Befehl](nachweise/e2e-01-repeat.txt) · [Vollständiges Ergebnis-JSON](nachweise/e2e-01-repeat.json)

### E2E-04 – Erstes Bezos-Einzelporträt

- Codex · 2026-12-09T09:49:38+01:00 (Europe/Zurich) · `30c5907` · `us-east-1`.
- Eingabe `Jeff Bezos.jpg` · SHA-256 `1b200ec838fec76e87e563e4a1a1b1261794853f92296c6b8864f5b766073c05`.
- Soll ist **Jeff Bezos als einziger Treffer**. Das zugehörige vollständige JSON muss lesbar sein.
- Ist ist **Jeff Bezos (99.99 %), Gina Riley (75.48 %)**. JSON vorhanden, Exitcode `0`, 0 unerkannte Gesichter.
- Upload-Schlüssel im Test und in CloudWatch `uploads/5e75402c52d447c7bd1e5ec3393b0cc6/Jeff Bezos.jpg`. Ergebnisobjekt `s3://gbs-fr-smoke-2db6366529-out/results/222a90bcc9eddc778ab8eab4ba654ed859ce83d4985e7d259056f253d0517c3a.json`.
- Fachlich teilweise bestanden. Jeff Bezos wurde gefunden. Der zusätzliche unerwartete Treffer Gina Riley bleibt als solcher dokumentiert.

![Screenshot von E2E-04 mit Aufruf, Lauf-ID, Ergebnis und Exitcode](nachweise/e2e-04.png)

[CLI-Text mit ausgeführtem Befehl](nachweise/e2e-04.txt) · [Vollständiges Ergebnis-JSON](nachweise/e2e-04.json)

### E2E-05 – Mehrere Personen auf dem Vergleichsbild

- Codex · 2026-12-09T09:49:47+01:00 (Europe/Zurich) · `30c5907` · `us-east-1`.
- Eingabe `Bezos und Sánchez.jpg` · SHA-256 `f1ce68b2664a94972e9e040041f39e2464cb37850792418c1e748e2cbc912ad9`.
- Soll ist **Jeff Bezos und Lauren Sánchez**. Das zugehörige vollständige JSON muss lesbar sein.
- Ist ist **Jeff Bezos (100.00 %), Laura Sánchez (99.84 %)**. JSON vorhanden, Exitcode `0`, 1 unerkannte Gesichter.
- Upload-Schlüssel im Test und in CloudWatch `uploads/9ffd098f49b2409a80046acb85b42c4c/Bezos und Sánchez.jpg`. Ergebnisobjekt `s3://gbs-fr-smoke-2db6366529-out/results/ca820f23d3c45447535900dae72477823181a553b0ca4031ce0221b90a5f4750.json`.
- Bestanden für beide abgebildeten Personen. AWS gab für Lauren Sánchez die Namensform «Laura Sánchez» aus. Dieselbe Namensform kommt auch in einer Bildlegende zur Person vor. [Vergleich der Namensform](https://www.hola.com/us/celebrities/20250630841041/lauren-sanchez-vintage-look-personal-message/)

![Screenshot von E2E-05 mit Aufruf, Lauf-ID, Ergebnis und Exitcode](nachweise/e2e-05.png)

[CLI-Text mit ausgeführtem Befehl](nachweise/e2e-05.txt) · [Vollständiges Ergebnis-JSON](nachweise/e2e-05.json)

### E2E-06 – Enges Einzelporträt im frischen Stack

- Codex · 2026-12-09T09:53:02+01:00 (Europe/Zurich) · `30c5907` · `us-east-1`.
- Eingabe `Jeff Bezos Einzelporträt.jpg` · SHA-256 `5c4685dc474fb119c2409f741d86921cbf3e50d02687468fd15a5cfcf388a8f9`.
- Soll ist **Jeff Bezos als einziger Treffer und vollständiges JSON**. Das zugehörige vollständige JSON muss lesbar sein.
- Ist ist **Jeff Bezos (100.00 %)**. JSON vorhanden, Exitcode `0`, 0 unerkannte Gesichter.
- Upload-Schlüssel im Test und in CloudWatch `uploads/df1dc82314c44e2f9417814ac59fd044/Jeff Bezos Einzelporträt.jpg`. Ergebnisobjekt `s3://gbs-fr-name-ebbafc191c-out/results/794b739f4de37747df8704172ad993462dd09817c605978ea2b62a45c2d14f75.json`.
- Bestanden. Im frischen Stack mit anderen Komponentennamen lieferte das engere Porträt ausschliesslich Jeff Bezos und das zugehörige JSON.

![Screenshot von E2E-06 mit Aufruf, Lauf-ID, Ergebnis und Exitcode](nachweise/e2e-06.png)

[CLI-Text mit ausgeführtem Befehl](nachweise/e2e-06.txt) · [Vollständiges Ergebnis-JSON](nachweise/e2e-06.json)

## Direkter Vergleich mit Rekognition

Die CLI-Abfrage von `RecognizeCelebrities` direkt auf demselben S3-Objekt des Laufs E2E-01 gab ebenfalls «Rob Nabors» mit `99.99987030029297` zurück. Damit ist die Abweichung bereits in der AWS-Antwort belegt. [Direktes CLI-Protokoll](nachweise/direct-rekognition.txt)
