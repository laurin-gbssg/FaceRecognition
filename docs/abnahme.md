# Projektorganisation

Laurin und Nicolas Rickenbach bearbeiten den GBS-Projektauftrag 2026 im Modul 346 zu zweit. Laurin hat die Zweiergruppe mit der Lehrperson geklärt. Abgabe ist am Mittwoch, 23. Dezember 2026, 23:59 Uhr. Die Einzelprüfung findet am Mittwoch, 6. Januar 2027, im Unterricht statt.

## Aufgabenverteilung

| Person | Aufgabe | Nachweis |
|---|---|---|
| Laurin | Masterprompt und Planung, Bereitstellung der ersten Fassung mit Codex, Lab-Tests mit Screenshots | [Durchstich](nachweise/durchstich.md) · [TEAM-01 bis TEAM-03](tests.md#gruppenläufe) |
| Nicolas | Umstellung der Skripte auf Bash, Vereinfachung von Skripten und Lambda-Funktion, Quellen und Kommentare im Code | Commits ab `c7870b4` · [KI-Nutzung](ki-nutzung.md) |
| Codex | Technische Abnahme ab frischem Klon nach README, zweimal Init und vier Bildläufe im Learner Lab | [Bash-Abnahme](tests.md#abnahme-der-bash-fassung) |
| Nicolas (geplant) | Persönliche Abnahme ab frischem Klon und Nachweis des eigenen Prüfschritts | Eigener Commit |
| Laurin (geplant) | Code-Review der Bash-Fassung und Gegenlesen der Dokumentation | Eigener Commit mit Review-Ergebnis |

## Zeitplan

| Zeitraum | Inhalt |
|---|---|
| Doppelstunde 1, 9. Dezember 2026 | Auftrag klären, Team bilden, technischer Durchstich mit Skripten, leerer Lambda-Funktion und Deployment. |
| Doppelstunde 2 | Erkennung und JSON-Ablage, Testskript, erste Lab-Tests, Umstellung auf Bash. |
| Doppelstunde 3 | Tests der Bash-Fassung im Lab, Dokumentation und KI-Offenlegung abschliessen. |
| Bis 23. Dezember 2026 | Lehrperson `frm1971` ins Repository einladen und Link per Teams abgeben. |

## Probleme und Kontakt mit der Lehrperson

Bei einem Blocker im Lab halten wir Befehl, Fehlermeldung und konkrete Frage fest und melden uns früh bei der Lehrperson. Bisher geklärt: die Zweiergruppe.

## Darstellungen in der Dokumentation

| Darstellung | Zweck |
|---|---|
| [Datenflussdiagramm](architektur.md) | Zeigt den Weg vom Upload über Lambda und Rekognition bis zur JSON-Datei. |
| Tabellen in [Architektur](architektur.md) und [Tests](tests.md) | Vergleichen Berechtigungen sowie Soll und Ist der Testläufe. |
| Terminal-Screenshots in den [Gruppenläufen](tests.md#gruppenläufe) | Belegen Befehl, Lauf-ID und Ergebnis jedes Testfalls. |

## Arbeitsprotokoll

| Datum | Wer | Was gemacht wurde | Stand |
|---|---|---|---|
| 16. Dezember 2026 | Claude | Repository geprüft und vier kleine Korrekturen in [`init.sh`](../scripts/init.sh), [`stack.json`](../infra/stack.json), [README](../README.md#fehlerdiagnose) und [KI-Nutzung](ki-nutzung.md) committet ([`12d94d4` bis `6390f76`](https://github.com/laurin-gbssg/FaceRecognition/compare/a893c21...6390f76)). Skripte lokal mit einer nachgebauten AWS CLI ausgeführt. | Kein Lab-Test. Die Eingabe in die Ubuntu-VM gelang nicht. |
| 16. Dezember 2026 | Laurin | Codex CLI in WSL (Ubuntu) heruntergeladen, gemäss eigener Angabe. | Lab-Tests TEAM-04 bis TEAM-06 offen. |
| 16. Dezember 2026, 10:35:46 Uhr MEZ | Codex | Frischen Klon, Werkzeugprüfung und STS in WSL gestartet. GitHub-Stand `ae0b5fe` über den GitHub-Connector bestätigt. Die Originaldateien für die Abnahme gelesen. | GitHub, Ubuntu-Paketarchiv und STS waren per DNS nicht erreichbar. `jq` fehlte. Kein Deployment und kein Bildtest ausgeführt. |
| 16. Dezember 2026 | Laurin, Codex | Laurin meldete einen erfolgreichen STS-Aufruf im eigenen Terminal. Codex wiederholte den STS-Aufruf ab 10:39:07 Uhr MEZ. | Der Codex-Aufruf scheiterte erneut an der Verbindung zum Endpunkt (Exitcode 255). |
| 16. Dezember 2026, vor dem erfolgreichen Lab-Lauf | Laurin, mit Anleitung von Claude | Laut Laurin blockierte ein symbolischer Link unter `~/.aws` anfangs den Start der Codex-Sandbox. Nach eigener Angabe ersetzte er den Link durch einen Ordner, installierte `jq` und `gh`, meldete sich mit `gh auth login` bei GitHub an und startete Codex mit Netzwerkzugriff für Shell-Befehle neu. | Codex prüfte `~/.aws` als regulären Ordner. Das Paketprotokoll belegt die Installation von `gh` um 10:43:36 Uhr und von `jq` um 10:43:37 Uhr MEZ. GitHub war über die Shell erreichbar, die GitHub-CLI-Anmeldung war aktiv und STS antwortete erfolgreich. |
| 16. Dezember 2026, 10:45–10:49 Uhr MEZ | Codex | Frischklon von `ae0b5fe`, Werkzeugprüfung und STS im Learner Lab erfolgreich. Vor dem Deployment die Abwesenheit des Standardstacks geprüft. Init legte den Stack an, die Wiederholung meldete identische Konfiguration. TEAM-04 zweimal sowie TEAM-05 und TEAM-06 ausgeführt und die vier xterm-Fenster erfasst. | Beide Init-Aufrufe und alle Bildläufe mit Exitcode 0. [Bash-Abnahme](tests.md#abnahme-der-bash-fassung) |
| 16. Dezember 2026, nach den Bildläufen | Codex | Eingangsbilder und JSON aus S3 erneut geladen. Vier Läufe anhand der Eingabe- und Ergebnisschlüssel mit CloudWatch und Terminal abgeglichen. Trigger, Lambda-Rolle, Aufrufberechtigung und Bucket-Einstellungen kontrolliert. | Alle vier Abgleiche und die [Ressourcenkontrolle](nachweise/bash-ressourcen.json) erfolgreich. Die technische Abnahme ist abgeschlossen. |

Offen sind die persönliche Abnahme durch Nicolas, Laurins Review, der A4-Druckcheck und die formale Abgabe.

Installation der Codex CLI in WSL nach der [Anleitung von OpenAI](https://learn.chatgpt.com/docs/windows/wsl):

```bash
curl -fsSL https://chatgpt.com/codex/install.sh | sh
codex
```

## Abschluss vor der Abgabe

- Nicolas hält seine persönliche Abnahme mit Datum, geprüftem Commit und Ergebnis in einem eigenen Commit fest. Die [technischen Nachweise](tests.md#abnahme-der-bash-fassung) stammen von Codex.
- Laurin hält sein Review der Skripte und der Anleitung mit Datum, geprüftem Commit, Befund und allfälligen Korrekturen in einem eigenen Commit fest.
- Beide prüfen die Screenshots, die Lesbarkeit des Datenflussdiagramms auf A4 und die Verweise auf Quellen und KI-Beiträge.
- Vor der Abgabe prüft Laurin den Zugriff von `frm1971` und sendet den Repository-Link in Teams.
