# Lab-Tests

```mermaid
flowchart LR
  A["E2E: Entwicklung (Codex, 9.12.)"] --> B["TEAM-01 bis 03: Python (Laurin, 9.12.)"] --> C["TEAM-04 bis 06: Bash (Codex, 16.12.)"] --> D["TEAM-07 bis 10: Abnahme Nicolas (16.12.)"]
```

Jeder Testfall hat ein Soll (erwartet), ein Ist (tatsächlich), ein Fazit und eine Massnahme. Alle Läufe: Region `us-east-1`, Ubuntu (WSL oder Lab-Terminal), Runtime `nodejs22.x`, Rolle `LabRole`. Die früheren Entwicklungsläufe (E2E) stehen mit allen Ausgaben in den [CLI-Aufzeichnungen](nachweise/lab-aufzeichnungen.md), der [ursprüngliche Protokollbestand](https://github.com/laurin-gbssg/FaceRecognition/tree/c84abb869eaa94ff00d0f5ec60f44532acfbb248/docs/nachweise) in der Git-Historie.

## Abnahme der Bash-Fassung

Tester: Codex, 16. Dezember 2026, Zeiten in MEZ (+01:00), Commit [`ae0b5fe`](https://github.com/laurin-gbssg/FaceRecognition/commit/ae0b5fea530cba979f7f5adf84b3a4f26ca70423). AWS CLI 2.35.1, jq 1.7, Git 2.43.0.

### Init und Wiederholung

| Lauf (Zeit) | Befehl | Exit | Soll | Ist | Fazit, Massnahme |
|---|---|---|---|---|---|
| Init 1 (10:46:21) | `bash scripts/init.sh` | 0 | Stack erstellen, Namen ausgeben | `gbs-fr-8efd63e65757`, `CREATE_COMPLETE` | Bestanden, keine |
| Init 2 (10:47:35) | `bash scripts/init.sh` | 0 | Gleiche Namen | Stack bereits aktuell | Bestanden, keine |

[Terminalausgabe](nachweise/bash-init.txt) · [AWS-Ressourcenkontrolle](nachweise/bash-ressourcen.json)

### Bildtests

Je Lauf wurden Foto und Ergebnis erneut aus S3 geladen. Das Foto entsprach bytegenau der Datei im Repository, das S3-JSON bytegenau dem lokalen Download. Namen und MatchConfidence waren in S3, CloudWatch und Terminal gleich. Die PNGs zeigen die Terminalfenster (xterm) der Läufe.

```mermaid
flowchart LR
  A[test.sh] --> B{Vergleich je Lauf-ID}
  S[S3-JSON] --> B
  W[CloudWatch] --> B
  B --> C[Alle 4 Abgleiche stimmen]
```

| Lauf (Zeit) | Befehl | Lauf-ID | Exit |
|---|---|---|---|
| TEAM-04 A (10:48:33) | `bash scripts/test.sh` | `02e898016d2e4d4ea81705852de59332` | 0 |
| TEAM-04 B (10:48:44) | `bash scripts/test.sh` | `b4d67db72ac1426d920b27a030416c40` | 0 |
| TEAM-05 (10:48:50) | `bash scripts/test.sh testbilder/ohne-gesichter.png` | `0f90edae0d1d4b37837cf7dde2b922fe` | 0 |
| TEAM-06 (10:48:56) | `bash scripts/test.sh testbilder/bezos-und-sanchez.jpg` | `25baaf5757ed4174960fd36a345872d0` | 0 |

| Lauf | Soll | Ist | Fazit | Massnahme |
|---|---|---|---|---|
| TEAM-04 A | Nur Jeff Bezos | Jeff Bezos, 99.99990844726562 % | Bestanden | Keine |
| TEAM-04 B | Gleiches Ergebnis, neue Datei | Jeff Bezos, 99.99990844726562 % | Bestanden | Keine |
| TEAM-05 | Kein Treffer | Meldung, `CelebrityFaces` leer | Bestanden | Keine |
| TEAM-06 | Jeff Bezos und Lauren Sánchez | Bezos 99.99857330322266 %, «Laura Sánchez» 99.8359375 %, 1 weiteres Gesicht | Bestanden | AWS-Namensform festgehalten |

**TEAM-04 A** · [S3- und CloudWatch-Abgleich](nachweise/team-04-a-abgleich.json)

![Terminal-Screenshot TEAM-04 A](nachweise/team-04-a.png)

**TEAM-04 B** · [S3- und CloudWatch-Abgleich](nachweise/team-04-b-abgleich.json)

![Terminal-Screenshot TEAM-04 B](nachweise/team-04-b.png)

**TEAM-05** · [S3- und CloudWatch-Abgleich](nachweise/team-05-abgleich.json)

![Terminal-Screenshot TEAM-05](nachweise/team-05.png)

**TEAM-06** · [S3- und CloudWatch-Abgleich](nachweise/team-06-abgleich.json)

![Terminal-Screenshot TEAM-06](nachweise/team-06.png)

### Geprüfte Ressourcen

Beide Buckets blockieren öffentlichen Zugriff, verschlüsseln mit AES256 und erzwingen den Besitzer (`BucketOwnerEnforced`). Nur der In-Bucket hat den Trigger. Die Aufrufberechtigung gilt nur für ihn und das Lab-Konto. Lambda nutzt `LabRole`. [Ressourcenkontrolle](nachweise/bash-ressourcen.json)

### Vorprüfung am 16. Dezember 2026

Codex erreichte um 10:35:46 und 10:39:07 MEZ AWS STS nicht (Exitcode 255, DNS), `jq` fehlte. Laurins STS-Aufruf im eigenen Terminal war erfolgreich. Nach den Korrekturen im [Arbeitsprotokoll](abnahme.md#arbeitsprotokoll) liefen die Tests.

## Abnahme Nicolas

Tester: Nicolas, 16. Dezember 2026, Zeiten in MEZ. Terminal des Learner Labs (Ubuntu 16.04, bash 4.3, Git 2.7.4, AWS CLI 2.42.3, jq 1.6). Frischer Klon von Commit [`de33f11`](https://github.com/laurin-gbssg/FaceRecognition/commit/de33f11), eigenes Lab-Konto. Der Stack `gbs-fr-0d22a6455f3d` stammt aus der Erstinstallation um 14:04 (`CREATE_COMPLETE`).

| Lauf (Zeit) | Befehl | Lauf-ID | Exit | Soll | Ist | Fazit | Massnahme |
|---|---|---|---|---|---|---|---|
| Init 1 (14:13:06) | `bash scripts/init.sh` | – | 0 | Konfiguration erstellen, Stack bestätigen | `config/project.local.json` erstellt, «Stack entspricht bereits der Konfiguration.» | Bestanden | Keine |
| Init 2 (14:14:02) | `bash scripts/init.sh` | – | 0 | Gleiche Namen, keine Änderung | «Stack entspricht bereits der Konfiguration.» | Bestanden | Keine |
| TEAM-07 A (14:14:30) | `bash scripts/test.sh` | `5f0e7c52e63a4fad9529e8dde88d1118` | 0 | Jeff Bezos | Jeff Bezos, 99.99990844726562 % | Bestanden | Keine |
| TEAM-07 B (14:14:48) | `bash scripts/test.sh` | `7e5b96ea533c45e88f8c09ef7311cafc` | 0 | Gleiches Ergebnis, neue Lauf-ID | Jeff Bezos, 99.99990844726562 %, eigene JSON-Datei | Bestanden | Keine |
| TEAM-08 (14:15:13) | `bash scripts/test.sh testbilder/ohne-gesichter.png` | `84d07dc11766417bba6f35344fe69804` | 0 | Kein Treffer | «Analyse erfolgreich. Keine bekannten Persönlichkeiten erkannt.» | Bestanden | Keine |
| TEAM-09 (14:15:30) | `bash scripts/test.sh testbilder/bezos-und-sanchez.jpg` | `3b7881de11ea4a20923fe4193dd8c3b6` | 0 | Jeff Bezos und Lauren Sánchez | Bezos 99.99857330322266 %, «Laura Sánchez» 99.8359375 % | Bestanden | Keine |

Befunde beim Vorgehen nach README:

| Befund | Ursache | Massnahme |
|---|---|---|
| `sudo apt install -y jq` scheitert im Lab-Terminal («a password is required») | Kein sudo im Lab-Terminal | Keine nötig, jq 1.6 ist dort vorinstalliert |
| `aws sts get-caller-identity` meldet `InvalidClientTokenId` | `~/.aws` war schreibgeschützt, `credentials` vom 23.09. veraltet, alte Zeile `AWS_SHARED_CREDENTIALS_FILE` in `~/.bashrc` | Schreibrecht wiederhergestellt, aktuelle Werte aus AWS Details eingetragen, Zeile entfernt |

![Init 1 und 2](nachweise/nicolas-init.png)

![TEAM-07 A](nachweise/nicolas-team-07a.png)

![TEAM-07 B](nachweise/nicolas-team-07b.png)

![TEAM-08](nachweise/nicolas-team-08.png)

![TEAM-09](nachweise/nicolas-team-09.png)

### Namen ändern (A4)

Tester: Nicolas, 16. Dezember 2026, Zeiten in MEZ, Commit [`e76eb9c`](https://github.com/laurin-gbssg/FaceRecognition/commit/e76eb9c). Zweite Konfiguration `config/project.b.local.json` mit Stack, Buckets und Funktion `gbs-fr-0d22a6455f3d-b…` neben dem bestehenden Stack.

| Lauf (Zeit) | Befehl | Lauf-ID | Exit | Soll | Ist | Fazit | Massnahme |
|---|---|---|---|---|---|---|---|
| Init 1 (14:20:32) | `bash scripts/init.sh --config config/project.b.local.json` | – | 0 | Neuer Stack mit den neuen Namen | `gbs-fr-0d22a6455f3d-b`, `CREATE_COMPLETE` | Bestanden | Keine |
| Init 2 (14:22:20) | gleich | – | 0 | Keine Änderung | «Stack entspricht bereits der Konfiguration.» | Bestanden | Keine |
| TEAM-10 (14:22:34) | `bash scripts/test.sh --config config/project.b.local.json` | `9012bb5baee547eb94c502387be85d99` | 0 | Jeff Bezos über die neuen Buckets | Jeff Bezos, 99.99990844726562 % | Bestanden | Keine |

![Init mit anderen Namen](nachweise/nicolas-a4-init.png)

![TEAM-10](nachweise/nicolas-a4-test.png)

## Gruppenläufe

Python-Fassung, 9. Dezember 2026, Terminalkonto `laurin`. Vorher scheiterten drei Aufrufe (10:25 MEZ) mit `InvalidClientTokenId`; nach neuer Anmeldung liefen die Tests. Massnahme: zuerst die AWS-Identität prüfen.

| Lauf (Zeit, Commit) | Befehl | Lauf-ID |
|---|---|---|
| TEAM-01 (10:35:26, `0d035c5`) | `python3 -B scripts/test.py 'images-local/Jeff Bezos Einzelporträt.jpg'` | `72121b0fb0ec4251ab56d966790cfa4b` |
| TEAM-02 (11:19:46, `52f3e4e`) | `python3 -B scripts/test.py testbilder/ohne-gesichter.png` | `510e070d9fd54ee5be86074d9f77ce93` |
| TEAM-03 (11:20:26, `52f3e4e`) | `python3 -B scripts/test.py testbilder/bezos-und-sanchez.jpg` | `91ae3ed0642e44859586340269cbfcd4` |

| Lauf | Soll | Ist | Fazit, Massnahme |
|---|---|---|---|
| TEAM-01 | Nur Jeff Bezos | Jeff Bezos 99.99990844726562 % | Bestanden, als Kontrollfall behalten |
| TEAM-02 | Kein Treffer | Meldung, Listen leer | Bestanden, als Kontrollfall behalten |
| TEAM-03 | Jeff Bezos und Lauren Sánchez | Bezos 99.99857330322266 %, «Laura Sánchez» 99.8359375 % | Bestanden, AWS-Namensform dokumentiert |

Jedem Befehl ging `date -Iseconds && git rev-parse --short HEAD &&` voraus.

### TEAM-01 · Einzelporträt Jeff Bezos

![TEAM-01 · Einzelporträt Jeff Bezos](nachweise/team-01-jeff-bezos.png)

### TEAM-02 · Nulltreffer

[Analyseantwort](nachweise/team-02-nulltreffer.json)

![TEAM-02 · Nulltreffer](nachweise/team-02-nulltreffer.png)

### TEAM-03 · Mehrpersonenbild

[Analyseantwort](nachweise/team-03-mehrpersonen.json)

![TEAM-03 · Mehrpersonenbild](nachweise/team-03-mehrpersonen.png)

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
