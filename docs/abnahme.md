# Projektorganisation

Laurin und Nicolas Rickenbach bearbeiten den GBS-Projektauftrag 2026 im Modul 346 zu zweit. Laurin hat die Zweiergruppe mit der Lehrperson geklärt. Abgabe ist am Mittwoch, 23. Dezember 2026, 23:59 Uhr. Die Einzelprüfung findet am Mittwoch, 6. Januar 2027, im Unterricht statt.

## Aufgabenverteilung

| Person | Aufgabe | Nachweis |
|---|---|---|
| Laurin | Masterprompt und Planung, Bereitstellung der ersten Fassung mit Codex, Lab-Tests mit Screenshots | [Durchstich](nachweise/durchstich.md) · [TEAM-01 bis TEAM-03](tests.md#gruppenläufe) |
| Nicolas | Umstellung der Skripte auf Bash, Vereinfachung von Skripten und Lambda-Funktion, Quellen und Kommentare im Code | Commits ab `c7870b4` · [KI-Nutzung](ki-nutzung.md) |
| Nicolas (geplant) | Inbetriebnahme nach README ab frischem Klon, Init und Test je zweimal | Testprotokoll TEAM-04 bis TEAM-06 |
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

Noch offen: Lehrperson `frm1971` einladen, Abnahme durch Nicolas und Review durch Laurin.

Installation der Codex CLI in WSL nach der [Anleitung von OpenAI](https://learn.chatgpt.com/docs/windows/wsl):

```bash
curl -fsSL https://chatgpt.com/codex/install.sh | sh
codex
```

## Abschluss vor der Abgabe

- Nicolas protokolliert die [Abnahme der Bash-Fassung](tests.md#abnahme-der-bash-fassung) in einem eigenen Commit.
- Laurin hält sein Review der Skripte und der Anleitung mit Datum, geprüftem Commit, Befund und allfälligen Korrekturen in einem eigenen Commit fest.
- Beide prüfen die Screenshots, die Lesbarkeit des Datenflussdiagramms auf A4 und die Verweise auf Quellen und KI-Beiträge.
- Vor der Abgabe prüft Laurin den Zugriff von `frm1971` und sendet den Repository-Link in Teams.
