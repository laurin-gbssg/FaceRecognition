# Projektorganisation

Zweiergruppe Laurin Polla und Nicolas Rickenbach (mit Lehrperson geklärt), Modul 346. Abgabe 23. Dezember 2026, 23:59 Uhr. Einzelprüfung 6. Januar 2027.

## Aufgabenverteilung

Wer was gemacht hat und was noch offen ist:

```mermaid
flowchart LR
  L[Laurin] --> L1[Planung, erste Fassung mit Codex, Lab-Tests]
  L --> L2[offen: Code-Review und Gegenlesen]
  N[Nicolas] --> N1[Bash-Umstellung, Vereinfachung, Kommentare]
  N --> N2[Abnahme TEAM-07 bis 14, Lauf mit anderen Namen]
  N --> N3[A4-Druckvorschau der Diagramme geprüft]
  N --> N4[offen: Code-Review]
  X[Codex] --> X1[Technische Abnahme 16.12.]
```

Nachweise: [TEAM-01 bis TEAM-03](tests.md#gruppenläufe-python-vorgängerfassung), Commits ab `c7870b4`, [Bash-Abnahme](tests.md#abnahme-der-bash-fassung), [Abnahme Nicolas](tests.md#abnahme-nicolas). Offene Beiträge folgen als eigene Commits.

## Zeitplan

```mermaid
flowchart TD
  A["Doppelstunde 1 (9.12.): Team, Durchstich"] --> B["Doppelstunde 2: Erkennung, Tests, Bash"] --> C["Doppelstunde 3: Lab-Tests Bash, Doku"] --> D["Bis 23.12.: frm1971 einladen, Teams-Abgabe"]
```

Bei einem Blocker halten wir Befehl, Fehlermeldung und Frage fest und melden uns früh bei der Lehrperson. Bisher geklärt: die Zweiergruppe.

## Arbeitsprotokoll

Alle Zeiten in MEZ. Die Commits belegen jeden Eintrag in der Git-Historie.

| Zeit | Wer | Was | Stand |
|---|---|---|---|
| 9.12., 09:28–11:33 | Laurin mit Codex | Durchstich S3–Lambda, Rekognition, Python-Skripte, TEAM-01 bis 03, Doku | Commits `c871f0f` bis `03a4c22` |
| 9.12., 14:21–14:46 | Nicolas mit Claude | Skripte von Python nach Bash übertragen, gekürzt, Quellen und Autoren ergänzt | Commits `c7870b4` bis `1007eed` |
| 16.12. | Claude | Vier kleine Korrekturen ([`12d94d4` bis `6390f76`](https://github.com/laurin-gbssg/FaceRecognition/compare/a893c21...6390f76)), Test mit nachgebauter AWS CLI | Kein Lab-Test, VM-Eingabe gelang nicht |
| 16.12. | Laurin | Codex CLI in WSL heruntergeladen (eigene Angabe) | Voraussetzung für TEAM-04 bis 06 |
| 16.12., 10:35–10:39 | Codex, Laurin | Vorprüfung | Codex ohne Netzwerk, Laurins STS-Aufruf erfolgreich |
| 16.12., vor 10:45 | Laurin mit Claude | Laut Laurin: `~/.aws`-Link ersetzt, `jq` und `gh` installiert, `gh auth login`, Codex mit Netzwerkzugriff neu gestartet | Von Codex bestätigt: `~/.aws` regulär, `gh` (10:43:36) und `jq` (10:43:37) installiert, GitHub und STS erreichbar |
| 16.12., 10:45–10:49 | Codex | Frischklon, zweimal Init, vier Bildläufe | Alle Exitcode 0 |
| 16.12., danach | Codex | Abgleich mit S3 und CloudWatch, [Ressourcenkontrolle](nachweise/bash-ressourcen.json) | Technische Abnahme abgeschlossen |
| 16.12., ab 11:02 | Claude, im Auftrag von Laurin | Dokumentation gekürzt, Mermaid-Diagramme ergänzt, altes SVG ersetzt | A4-Druckvorschau von Nicolas geprüft (siehe unten) |
| 16.12., 14:04–14:23 | Nicolas mit Claude | Lab-Terminal: Zugang repariert, frischer Klon, zweimal Init, vier Bildläufe, Lauf mit anderen Namen | [Abnahme Nicolas](tests.md#abnahme-nicolas), alle Exitcode 0 |
| 16.12., 14:27 | Nicolas | A4-Druckvorschau (Hochformat) aller 9 Mermaid-Diagramme in README, `architektur.md`, `abnahme.md`, `tests.md` und `ki-nutzung.md` auf GitHub | Alle sichtbar, lesbar, nichts abgeschnitten |
| 16.12., 14:36–14:43 | Nicolas mit Claude | Schlussbereinigung von Code und Doku, Python-Entwicklungsprotokolle durch Zusammenfassung ersetzt, Nachtest im Lab | [Nachtest](tests.md#nachtest-nach-der-schlussbereinigung): Init zweimal, drei Bilder und ein Fehlerfall wie erwartet |

## Abschluss vor der Abgabe

- Nicolas: Code-Review von `lambda/` und `scripts/` mit Datum, Commit und Befund committen.
- Laurin: Review von Skripten und Anleitung mit Datum, Commit und Befund committen.
- Beide: Screenshots, Quellen und KI-Angaben prüfen.
- Laurin: Zugriff von `frm1971` prüfen und Link per Teams senden.
