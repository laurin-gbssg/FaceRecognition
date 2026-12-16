# Lab-Tests

Codex führte die protokollierten Läufe am 9. Dezember 2026 von Ubuntu in WSL aus. Das Lab lief in `us-east-1` mit `nodejs22.x` und `LabRole`. Die [CLI-Aufzeichnungen](nachweise/lab-aufzeichnungen.md) enthalten je Lauf Zeitpunkt und Zeitzone, Commit, Befehl, Lauf-ID, S3-Schlüssel, JSON-Pfad und Exitcode. Der [ursprüngliche Protokollbestand](https://github.com/laurin-gbssg/FaceRecognition/tree/c84abb869eaa94ff00d0f5ec60f44532acfbb248/docs/nachweise) ist in der Git-Historie verfügbar.

## Testbilder

Die drei mitgelieferten Dateien sind bytegleich mit den in E2E-02, E2E-05 und E2E-06 getesteten Bildern. Die lokalen Namen aus den früheren Protokollen stehen in Klammern.

| Datei | Herkunft und Nutzung |
|---|---|
| `Porträt Test.jpg` | Barack Obama, US-Bundeswerk von Pete Souza. [Quelle und Nutzung](https://commons.wikimedia.org/wiki/File:President_Barack_Obama.jpg) |
| [ohne-gesichter.png](../testbilder/ohne-gesichter.png) (`Ohne Gesichter.png`) | Einfarbiges Testbild, von Codex für das Projekt erzeugt. |
| `Zwei Persönlichkeiten.jpg` | Barack Obama und Joe Biden, US-Bundeswerk von Chuck Kennedy. [Quelle und Nutzung](https://commons.wikimedia.org/wiki/File:Official_portrait_of_President_Obama_and_Vice_President_Biden_2012.jpg) |
| `Jeff Bezos.jpg` | Ausschnitt eines Fotos von Tim D. Godbee, US-Bundeswerk. [Quelle und Nutzung](https://commons.wikimedia.org/wiki/File:Amazon_CEO_and_founder_Jeff_Bezos_in_Seattle,_March_3,_2016.JPG) |
| [bezos-und-sanchez.jpg](../testbilder/bezos-und-sanchez.jpg) (`Bezos und Sánchez.jpg`) | Jeff Bezos und Lauren Sánchez, Andrew Parsons / No 10 Downing Street. Vorhandener Commons-Ausschnitt, unverändert übernommen. [Quelle](https://commons.wikimedia.org/wiki/File:Lauren_S%C3%A1nchez_and_Jeff_Bezos.jpg) · [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) |
| [jeff-bezos.jpg](../testbilder/jeff-bezos.jpg) (`Jeff Bezos Einzelporträt.jpg`) | Ausschnitt eines Fotos von Adrian Cadiz, US-Bundeswerk, unverändert übernommen. [Quelle und Nutzung](https://commons.wikimedia.org/wiki/File:Secretary_of_Defense_Ash_Carter_meets_with_Jeff_Bezos%2C_May_5%2C_2016_%281%29_%28cropped%29.jpg) |

## Soll, Ist und Massnahme

In allen acht Analysen lag wie erwartet ein lesbares JSON für den jeweiligen Upload vor. Die exakten Konfidenzwerte stehen in den verlinkten CLI-Ausgaben.

| Lauf | Fachliches Soll | Ist und Fazit | Massnahme oder Empfehlung |
|---|---|---|---|
| [Vorprüfung](nachweise/lab-aufzeichnungen.md#vorprüfung) | Barack Obama | Rob Nabors. Fachliches Soll verfehlt. | Die Zuordnung mit dem endgültigen Testskript erneut prüfen. |
| [E2E-01](nachweise/lab-aufzeichnungen.md#e2e-01) · Obama | Barack Obama | Rob Nabors. Fachliches Soll verfehlt. Der [direkte Rekognition-Aufruf](nachweise/lab-aufzeichnungen.md#direkter-rekognition-aufruf) lieferte denselben Namen. [JSON](nachweise/e2e-01.json) | Fehlzuordnung als Grenze der AWS-Erkennung festhalten und ein anderes Einzelporträt prüfen. |
| [E2E-02](nachweise/lab-aufzeichnungen.md#e2e-02) · Ohne Gesichter | Leere Trefferliste | Nulltreffer mit Erfolgsmeldung. Bestanden. [JSON](nachweise/e2e-02.json) | Bild als Kontrolle für die erfolgreiche Nulltreffer-Ausgabe behalten. |
| [E2E-03](nachweise/lab-aufzeichnungen.md#e2e-03) · Obama und Biden | Barack Obama und Joe Biden | Rob Nabors und Joe Biden. Fachliches Soll teilweise erfüllt. | Ein Vergleichsbild für zwei Treffer prüfen und die Abweichung festhalten. |
| [E2E-01-R](nachweise/lab-aufzeichnungen.md#e2e-01-r) · Wiederholung | Barack Obama und neuer Ergebnisschlüssel | Wieder Rob Nabors. Ein eigener Ergebnisschlüssel belegt die technische Wiederholung. | Beide Lauf-IDs und die Fehlzuordnung im Vergleich festhalten. |
| [E2E-04](nachweise/lab-aufzeichnungen.md#e2e-04) · Bezos, erstes Porträt | Nur Jeff Bezos | Jeff Bezos und Gina Riley. Fachliches Soll teilweise erfüllt. | Zusatztreffer dokumentieren und ein engeres Porträt vergleichen. |
| [E2E-05](nachweise/lab-aufzeichnungen.md#e2e-05) · Bezos und Sánchez | Jeff Bezos und Lauren Sánchez | Jeff Bezos und «Laura Sánchez». Zwei passende Personen mit abweichender Namensform. [JSON](nachweise/e2e-05.json) | Die API-Namensform erhalten und Namensvarianten im Soll vermerken. |
| [E2E-06](nachweise/lab-aufzeichnungen.md#e2e-06) · Bezos, enges Porträt | Nur Jeff Bezos | Nur Jeff Bezos im frisch installierten Stack. Bestanden. [JSON](nachweise/e2e-06.json) | Dieses Porträt für die wiederholbare Einzelprüfung verwenden. |

## Installation und Wiederholung

- [Erster Durchstich](nachweise/durchstich.md) mit Commit, Zeitpunkt und identischem S3-Schlüssel im Test und in CloudWatch.
- [Stack-Update](nachweise/lab-aufzeichnungen.md#init--stack-update) und [Wiederholung](nachweise/lab-aufzeichnungen.md#init--wiederholung) mit derselben Konfiguration.
- [Neuanlage mit anderen Namen](nachweise/lab-aufzeichnungen.md#init--neuanlage-mit-anderen-namen) und [Wiederholung](nachweise/lab-aufzeichnungen.md#init--wiederholung-mit-anderen-namen). E2E-06 prüft dort ein Bild mit Leerzeichen im Pfad.
- [Tatsächliche AWS-Ressourcen und Rechte](nachweise/ressourcen.md).
- [Nachprüfung der gestrafften Fassung](nachweise/lab-aufzeichnungen.md#nachprüfung-der-gestrafften-fassung) mit Update, Wiederholung und erfolgreichem Einzelporträt-Test.
- [E2E-01](nachweise/lab-aufzeichnungen.md#e2e-01) und [E2E-01-R](nachweise/lab-aufzeichnungen.md#e2e-01-r) nutzten dasselbe Foto. Beide Tests lieferten ein eigenes Ergebnis mit unterschiedlichem S3-Schlüssel. Die fachliche Fehlzuordnung ist in beiden Läufen dokumentiert.
- [Abgleich von Lambda-Logs, JSON und Terminal](nachweise/ressourcen.md#gleiche-ergebnisse-in-cloudwatch-json-und-testkonsole) für Nulltreffer, zwei Treffer und Einzelporträt.

## Gruppenläufe

TEAM-01 bis TEAM-03 liefen mit der Python-Fassung der Skripte (Commits `0d035c5` und `52f3e4e`). Seit Commit `c7870b4` sind die Skripte in Bash geschrieben. Die Läufe mit der Bash-Fassung und der vereinfachten Lambda-Funktion folgen als TEAM-04 bis TEAM-06.

Am 9. Dezember 2026 um 10:25:52, 10:25:56 und 10:25:59 Uhr MEZ scheiterten die drei Bildtest-Aufrufe des Projektmitglieds `laurin` unter Ubuntu in WSL bei Commit `0d035c5` bereits an `sts get-caller-identity` mit `InvalidClientTokenId`. In diesen Versuchen wurde kein Bild hochgeladen. Nach erneuter Anmeldung mit den Lab-Werten lief TEAM-01 erfolgreich. Bei diesem Fehler prüfen wir künftig zuerst die AWS-Identität.

### TEAM-01 · Einzelporträt Jeff Bezos

| Feld | Nachweis |
|---|---|
| Testperson und Rahmen | Projektmitglied am Terminalkonto `laurin`, 9. Dezember 2026, 10:35:26 Uhr MEZ, Ubuntu in WSL, Region `us-east-1`, Commit `0d035c5`. |
| Eingabe und Ablauf | `Jeff Bezos Einzelporträt.jpg`, Herkunft und Nutzung gemäss Testbildliste. Befehl `date -Iseconds && git rev-parse --short HEAD && python3 -B scripts/test.py 'images-local/Jeff Bezos Einzelporträt.jpg'`. Lauf-ID `72121b0fb0ec4251ab56d966790cfa4b`. |
| Soll | Jeff Bezos als einziger Treffer mit MatchConfidence und eine passende JSON-Datei. |
| Ist | Ein Treffer, Jeff Bezos mit `99.99990844726562 %`. Lesbares JSON in `results/72121b0fb0ec4251ab56d966790cfa4b.json`. S3-Objekt `s3://gbs-fr-name-ebbafc191c-out/results/6e2e75e08adbcf3c61bf90f9c53885aa94abf21df715f995d95c879e626582a0.json`. |
| Ergebnis und Massnahme | Bestanden. Das Bild als Einzelporträt-Kontrollfall behalten. |

![Echter Terminal-Screenshot von TEAM-01 mit Befehl, Zeitpunkt, Commit, Lauf-ID und Ergebnis](nachweise/team-01-jeff-bezos.png)

*TEAM-01 zeigt die Übereinstimmung von Testlauf und Ergebnis. Die Lauf-ID steht im Upload-Schlüssel und im Namen der lokalen JSON-Datei.*

### TEAM-02 · Nulltreffer

| Feld | Nachweis |
|---|---|
| Testperson und Rahmen | Laurin (Terminalkonto `laurin`), 9. Dezember 2026, 11:19:46 Uhr MEZ, Ubuntu in WSL, Region `us-east-1`, Commit [`52f3e4e`](https://github.com/laurin-gbssg/FaceRecognition/commit/52f3e4e4a261321c7ddbb83bd2e9dc5e5c087f7f). |
| Eingabe und Ablauf | [Einfarbiges Testbild aus dem Projekt](#testbilder). Befehl `date -Iseconds && git rev-parse --short HEAD && python3 -B scripts/test.py testbilder/ohne-gesichter.png`. Lauf-ID `510e070d9fd54ee5be86074d9f77ce93`. |
| Soll | Die Analyse endet erfolgreich ohne Treffer. Sie liefert eine JSON-Datei für diesen Upload mit leerem `CelebrityFaces`. |
| Ist | Das Terminal meldete «Analyse erfolgreich. Keine bekannten Persönlichkeiten erkannt.» Die Datei `results/510e070d9fd54ee5be86074d9f77ce93.json` enthält leere Listen für `CelebrityFaces` und `UnrecognizedFaces`. [Heruntergeladene Analyseantwort](nachweise/team-02-nulltreffer.json) |
| Ergebnis und Massnahme | Bestanden. Meldung und JSON entsprechen dem Soll. Das einfarbige Bild bleibt der Kontrollfall für eine erfolgreiche Analyse ohne Treffer. |

![Terminal-Screenshot von TEAM-02 mit Befehl, Zeitpunkt, Commit, Lauf-ID, Nulltreffer-Meldung und JSON-Pfad](nachweise/team-02-nulltreffer.png)

*TEAM-02 zeigt die erfolgreiche Nulltreffer-Meldung. Die Lauf-ID ordnet die JSON-Datei dem Upload eindeutig zu.*

### TEAM-03 · Mehrpersonenbild

| Feld | Nachweis |
|---|---|
| Testperson und Rahmen | Terminalkonto `laurin`, Screenshot von Laurin, 9. Dezember 2026, 11:20:26 Uhr MEZ, Ubuntu in WSL, Region `us-east-1`, Commit [`52f3e4e`](https://github.com/laurin-gbssg/FaceRecognition/commit/52f3e4e4a261321c7ddbb83bd2e9dc5e5c087f7f). |
| Eingabe und Ablauf | [Mehrpersonenbild und CC-BY-2.0-Nutzung](#testbilder). Befehl `date -Iseconds && git rev-parse --short HEAD && python3 -B scripts/test.py testbilder/bezos-und-sanchez.jpg`. Lauf-ID `91ae3ed0642e44859586340269cbfcd4`. |
| Soll | Jeff Bezos und Lauren Sánchez mit `MatchConfidence` und einer eigenen JSON-Datei. Im früheren Lauf E2E-05 lieferte Rekognition für Lauren die Namensform «Laura Sánchez». |
| Ist | Jeff Bezos mit `99.99857330322266 %` und «Laura Sánchez» mit `99.8359375 %`. `results/91ae3ed0642e44859586340269cbfcd4.json` enthält beide Treffer und ein nicht zugeordnetes Gesicht in `UnrecognizedFaces`. [Heruntergeladene Analyseantwort](nachweise/team-03-mehrpersonen.json) |
| Ergebnis und Massnahme | Bestanden. Beide erwarteten Personen sind in der JSON-Datei und der Terminalausgabe vorhanden. Die AWS-Namensform bleibt erhalten und ist hier dokumentiert. |

![Terminal-Screenshot von TEAM-03 mit Befehl, Zeitpunkt, Commit, Lauf-ID, zwei Namen mit MatchConfidence und JSON-Pfad](nachweise/team-03-mehrpersonen.png)

*TEAM-03 zeigt zwei Treffer mit den Werten aus der zum Upload gehörenden JSON-Datei.*

## Abnahme der Bash-Fassung

Nicolas startet mit einem frischen Klon, einem aktiven Learner Lab und der [Inbetriebnahme im README](../README.md#inbetriebnahme). Für eine nachweisbare Erstinstallation muss der gewählte Stack im Lab noch fehlen. Falls der Standardstack schon existiert, nutzt Nicolas ein frisches Lab-Konto oder die im README beschriebene separate Konfiguration. Bestehende Stacks und Daten bleiben dabei erhalten.

```bash
date -Iseconds && git rev-parse --short HEAD
bash scripts/init.sh
bash scripts/init.sh
bash scripts/test.sh
bash scripts/test.sh testbilder/ohne-gesichter.png
bash scripts/test.sh testbilder/bezos-und-sanchez.jpg
bash scripts/test.sh
```

Bei einer separaten Konfiguration erhalten alle Init- und Testaufrufe `--config DATEI`. Der erste Init-Aufruf soll die Ressourcen anlegen und die Namen ausgeben. Der zweite soll mit denselben Namen erfolgreich enden. Die beiden Durchläufe mit dem Einzelporträt müssen verschiedene Lauf-IDs und unterschiedliche JSON-Pfade zeigen.

| Fall | Soll | Ist und Nachweis |
|---|---|---|
| TEAM-04 · Einzelporträt | Nur Jeff Bezos mit `MatchConfidence`. JSON im Out-Bucket und lokal. Wiederholung mit eigener Lauf-ID. | Offen |
| TEAM-05 · Nulltreffer | Exitcode 0, Nulltreffer-Meldung und leere `CelebrityFaces`-Liste. | Offen |
| TEAM-06 · Mehrpersonenbild | Jeff Bezos und Lauren Sánchez mit `MatchConfidence`. Die Namensform «Laura Sánchez» ist bereits als AWS-Ausgabe belegt. | Offen |

Zu jedem Lauf gehören Testperson, Zeit mit Zeitzone, Commit, Exitcode, Erwartung, beobachtetes Ergebnis, Fazit und bei Abweichungen eine Massnahme. Die Screenshots zeigen den Befehl, die Lauf-ID und das Ergebnis. Nicolas prüft auch, ob CloudWatch, die JSON-Datei im Out-Bucket und die Terminalausgabe dieselben Treffer melden. Die [Ressourcenkontrolle](nachweise/ressourcen.md) zeigt die Einstellungen für beide Buckets, die Aufrufberechtigung und die `LabRole`.
