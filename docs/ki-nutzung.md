# KI-Nutzung

Das Diagramm zeigt, wer was beigetragen hat, die Tabelle die Details je Komponente. «offen» heisst: noch nicht geprüft oder nicht bekannt.

```mermaid
flowchart LR
  X[Codex] --> P[Python-Fassung, Infrastruktur, Doku, Lab-Abnahme]
  C[Claude] --> B[Bash-Übertragung, Korrekturen, Doku-Kürzung, Ausführung der Abnahme]
  H[Laurin und Nicolas] --> E[Entscheide, Anpassungen, eigene Tests, Reviews]
```

| Komponente | Tool | Umfang und übernommen | Eigene Entscheide und Beiträge | Menschliche Prüfung |
|---|---|---|---|---|
| Masterprompt und Planung · [Projektorganisation](abnahme.md) | Codex | Abgleich mit dem Auftrag, Aufgabenübersicht; KI-Hilfe beim Masterprompt selbst offen | Wunsch nach einfachem Linux-Ablauf, Zweiergruppe | Freigabe laut Laurin mit Lehrperson geklärt |
| Architektur · [Datenfluss und Rechte](architektur.md) | Codex, Claude | Datenfluss und Rechte beschrieben; Claude: Kürzung und Mermaid-Diagramme | Gruppe: selbst und mithilfe von Prompts angepasst | Laurin und Nicolas: gegengelesen |
| Diagramme (Mermaid) in README und `docs/` | Claude | Datenfluss, Rechte, Installation, Organisation; ersetzen das frühere SVG von Codex | Laurin: Auftrag zur Kürzung | Nicolas: alle 9 Diagramme am 16.12. in der A4-Druckvorschau geprüft, lesbar und vollständig |
| Infrastruktur · [CloudFormation](../infra/stack.json) und [Beispielkonfiguration](../config/project.example.json) | Codex, Claude | Vorlage und Konfiguration; Claude: Angaben zu Autoren und Quellen | Gruppe: selbst und mithilfe von Prompts angepasst | Codex prüfte die AWS-Ressourcen; Nicolas: [Neuanlage mit anderen Namen](tests.md#namen-ändern-a4) |
| Lambda · [index.js](../lambda/index.js) | Codex, Claude | Codex: Handler; Claude: Kürzung, Kommentare | Nicolas liess am 9.12. vereinfachen | Nicolas: Code-Review 16.12., Befund gut |
| Init · [init.sh](../scripts/init.sh) und [common.sh](../scripts/common.sh) | Codex, Claude | Codex: Python-Fassung; Claude: Bash, Argumentprüfung | Laurin: kurzer Ablauf; Nicolas: Bash statt Python | Lab-Lauf durch Codex; Nicolas: [Abnahme](tests.md#abnahme-nicolas) |
| Testskript · [test.sh](../scripts/test.sh) | Codex, Claude | Codex: Upload, Warten, Ausgabe; Claude: Bash | Laurin: Tests und Screenshots; Nicolas: Bash | Bash-Läufe durch Codex; Nicolas: [Abnahme](tests.md#abnahme-nicolas) |
| Dokumentation · [README](../README.md) und [Testprotokoll](tests.md) | Codex, Claude | Codex: Texte; Claude: Hinweise, Ergänzungen, Kürzung | Laurin: Rückmeldung, Screenshots, Auftrag zur Kürzung | Laurin und Nicolas: gegengelesen |
| Testplanung und Testbilder · [Quellen](tests.md#testbilder), `testbilder/` | Codex | Soll für drei Fälle, Bilder und Quellen | Gruppe: selbst und mithilfe von Prompts angepasst | Ergebnisse dokumentiert |
| Lab-Tests und Fehlersuche · [Erkenntnisse](tests.md#erkenntnisse-aus-der-entwicklung) | Codex | Lab-Läufe, Vergleich, Protokolle | Laurin: Anmeldung und eigene Läufe | TEAM-01 bis 03 mit Original-Screenshots |

## Ergänzungen vom 16. Dezember 2026

- Codex: Fehlermeldungen in [`init.sh`](../scripts/init.sh), Antwortprüfung in [`test.sh`](../scripts/test.sh), [Bash-Abnahme](tests.md#abnahme-der-bash-fassung) mit Screenshots und Abgleich.
- Claude: Ablehnung unbekannter Argumente, Angaben in [`stack.json`](../infra/stack.json), Hinweis zum Session Token im [README](../README.md#fehlerdiagnose). Geprüft mit `bash -n` und AWS-CLI-Attrappe.
- Claude: Anleitung zu WSL, Codex CLI und den Blockern (laut Laurin), [Arbeitsprotokoll](abnahme.md#arbeitsprotokoll), Kürzung der Dokumentation mit Mermaid-Diagrammen.
- Claude: [Abnahme TEAM-07 bis TEAM-14](tests.md#abnahme-nicolas), [Lauf mit anderen Namen](tests.md#namen-ändern-a4) und [Nachtest](tests.md#nachtest-nach-der-schlussbereinigung): Ausführung im Lab-Terminal mit Unterstützung von Claude, Ergebnisse von Nicolas geprüft.
- Claude: Schlussbereinigung im Auftrag von Nicolas: kürzere Antwortprüfung in `test.sh`, Ausgabeordner vor dem Upload prüfen, `stack.json` ohne Standardwert `LoggingConfig`, Protokolle der Python-Entwicklungsläufe durch eine Zusammenfassung in `tests.md` ersetzt (Originale in der Git-Historie).

Unbekannte Nutzung bleibt als offen vermerkt. «Keine KI verwendet» steht nur, wenn das Team es bestätigt.
