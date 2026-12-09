# Planung und Abnahme

Grundlage ist der offizielle GBS-Projektauftrag 2026 für Modul 346, Abschnitt 1 «Aufgabenstellung» und Abschnitt 2 «Bewertungskriterien». Abgabetermin ist Mittwoch, 23. Dezember 2026, 23:59 Uhr. Die schriftliche Einzelprüfung findet am Mittwoch, 6. Januar 2027, im Unterricht statt. Zusammen ergeben Projektarbeit und Prüfung die dritte Modulnote, die zur Hälfte in die Modulgesamtnote eingeht.

## Drei Doppelstunden und Zuständigkeiten

| Tatsächliches Teammitglied | Vorgeschlagene Aufgabe | Ergebnis | Doppelstunde | Abhängigkeit | Nachweis |
|---|---|---|---|---|---|
| Offen | Infrastruktur und Deployment | Lab-Preflight, Stack-Aufbau, Init und Wiederholung | 1–2 | Lab-Identität, Region und Rolle | Eigene Infrastruktur-Commits, LAB-01 und LAB-02 |
| Offen | Lambda und Ergebnisverarbeitung | Minimalfunktion, Erkennung, vollständiges JSON, Verarbeitung von Records und Fehlern | 1–2 | Trigger und vereinbarte Schlüssel | Eigene Lambda-Commits, LAB-06 |
| Offen | Testautomatisierung und Dokumentationsintegration | Upload, Polling, JSON-Prüfung, Konsolenausgabe und verknüpfte Protokolle | 1–3 | Gemeinsame Konfiguration, Rolle für die unabhängige Probe bestimmen | Eigene Test- und Dokumentationscommits, E2E-01–03, LAB-03–05 |

1. **Doppelstunde 1.** Den offiziellen Auftrag gemeinsam bestätigen, Gruppe und Aufgaben festhalten, Linux-Zugang und erlaubte Lab-Werte prüfen. Mit Skripten und der leeren Lambda-Funktion aus `lambda/durchstich.js` früh ins Lab deployen. S3-Upload und Lambda-Log über den Schlüssel verknüpfen. Die Verantwortlichen prüfen und committen ihre Beiträge selbst.
2. **Doppelstunde 2.** Bildanalyse und Testskript im Analysemodus integrieren. Vollständige Antwort, Treffer, Nulltreffer und Fehlerpfade prüfen. Wiederholung, Namen und Zuordnung im Lab prüfen. Jede Person prüft den Beitrag einer anderen Person und erklärt den zugehörigen Teil des Datenflusses.
3. **Doppelstunde 3.** Drei Lab-Fälle dokumentieren und die Anleitung ab frischem Checkout erproben. Betroffene Schritte nach Korrekturen wiederholen. Darstellungen, Quellen, KI-Offenlegung, eigene Beiträge und Zugriffsrechte prüfen.

Plant regelmässige Commits für echte Änderungen ein. Mögliche Grenzen sind Durchstich, Erkennung mit JSON, Testskript und Korrekturen nach Lab-Läufen. Die vorhandene Historie und eventuelle Verspätungen werden anhand echter Commits festgehalten. Laut Raster führt ein erster Commit erst in der letzten Woche vor Abgabe zu Gütestufe 0 bei B2. Ein als Codex-Beitrag deklarierter Erstimport ist ein technischer Startstand. Für B1 und B2 zählen die individuellen Beiträge und der tatsächlich nachgewiesene frühe Lab-Durchstich mit anschliessender Entwicklung.

**Lehrpersonenkontakt.** Die Gruppe meldet ihre Zusammensetzung selbst. Falls das Lab einen benötigten Schritt blockiert, hält sie getesteten Befehl, bereinigte Fehlermeldung und konkrete Frage fest und kontaktiert die Lehrperson früh. Ein erfolgter Kontakt ist offen.

## Raster A1–C4

| Kriterium | Verlangter Nachweis | Konkreter Dateipfad oder Commit | Status | Noch nötige Handlung |
|---|---|---|---|---|
| A1 | Unabhängige Inbetriebnahme ab frischem Checkout allein nach README | [README](../README.md), [LAB-05](tests.md) | Anleitung vorhanden, Lab-Nachweis offen | Eine unabhängige Person wählen. Sie folgt der Anleitung, protokolliert und wiederholt nötige Schritte. |
| A2 | Drei reale Testfälle mit Screenshots, Ergebnissen, Testperson, Zeitpunkt und Fazit | [E2E-01–03 und Protokoll](tests.md) | Offen | Bilder und Soll festlegen, Läufe durchführen und Screenshots aus jedem Lauf verlinken. |
| A3 | Funktionierende AWS-Komponenten, Trigger, vollständiges JSON, Rechte und dokumentierter Code | [Lambda](../lambda/index.js), [Stack](../infra/stack.json), [Architektur](architektur.md), [LAB-06](tests.md) | Lokal geprüft, Lab-Nachweis offen | Rolle und Berechtigungen ermitteln, Lambda-Logs und vollständiges Ergebnis derselben Analyse sichern. Tatsächliche Beiträge nachführen. |
| A4 | Init und Test automatisch, Namen parametriert, beide Skripte wiederholt erfolgreich | [Init](../scripts/init.py), [Test](../scripts/test.py), [Konfiguration](../config/project.example.json), [LAB-02–04](tests.md) | Lokal mit Ersatzantworten geprüft, Lab-Nachweis offen | Beide Skripte wiederholen, Namensänderung und Leerzeichen im Linux-Lauf dokumentieren. |
| B1 | Beiträge aller drei Mitglieder, Zeitplanung und bei Bedarf Lehrpersonenkontakt | [Drei Doppelstunden](abnahme.md), Commit-IDs offen | Offen | Personen, Zusagen und Reviews eintragen, eigene Commits verlinken, einen erfolgten Kontakt dokumentieren. |
| B2 | Früher technischer Durchstich und regelmässige echte Commits | [LAB-01](tests.md), Commit-IDs offen | Offen | Durchstich früh im Lab durchführen und tatsächlich entstandene Commits der Entwicklungsphasen verlinken. |
| C1 | Konsistente Struktur, README, `.gitignore` und relativ erreichbare Dateien | [README](../README.md), [Git-Ausnahmen](../.gitignore), [Git-Dateiattribute](../.gitattributes) | Entwurf vorhanden, frischer Git-Checkout offen | Layout und ignorierte Dateien im Gruppenrepository prüfen. |
| C2 | Markdown zu Ausgangslage, Architektur, Inbetriebnahme, Tests, Fehlern, Quellen und KI | [README](../README.md), [Architektur](architektur.md), [Tests](tests.md), [KI-Nutzung](ki-nutzung.md) | Entwurf vorhanden, echte Lab-Angaben offen | Tatsächliche Lab-Werte und Ergebnisse ergänzen, Befehle auf Linux und Markdown auf der Git-Plattform prüfen. |
| C3 | Darstellungen erfüllen alle sieben Rasterpunkte und sind auf A4 lesbar | [Diagramm](diagramme/datenfluss.svg), [Architektur](architektur.md), [Testprotokoll](tests.md) | Diagramm lokal auf A4 geprüft. Screenshots und Gesamtprüfung offen. | Sieben Punkte unten auf tatsächlicher Git-Plattform und für die vollständige Dokumentation in der A4-Druckvorschau abhaken. |
| C4 | KI-Offenlegung pro Komponente, tatsächliche Übernahme, eigene Anpassungen und Prüfung | [KI-Nutzung](ki-nutzung.md) | Codex-Entwurf erfasst, Gruppenprüfung offen | Nur tatsächlich Übernommenes eintragen, eigene Entscheidungen und Prüfnachweise verlinken. |

## Sieben Prüfpunkte für C3

- [ ] Diagramm, Bilder und Tabellen stehen bei der Information, die sie erläutern.
- [ ] Datenfluss als Diagramm, Vergleich als Tabelle und tatsächlicher Lauf als Screenshot dargestellt.
- [ ] Schrift, Linien und Screenshot-Inhalte auf der Git-Plattform und in der A4-Druckvorschau kontrastreich und lesbar.
- [ ] Beschriftungen und Namen stimmen mit den im Lab eingesetzten Komponenten überein.
- [ ] Jede Darstellung zeigt eine konkrete Aussage wie Trigger-Richtung oder Soll-Ist-Abgleich.
- [ ] Begleittext oder Legende erklärt den relevanten Ausschnitt jeder Darstellung.
- [ ] Diagramm, Tabellen und Screenshots passen zum Kontext und stimmen mit Code, Konfiguration oder Testlauf überein.

## Abgabe und Einzelprüfung

Die Gruppe lädt `frm1971` in GitLab oder GitHub ein, prüft Leserechte und schickt den Repository-Link per Teams. Nach dem Abgabetermin keine Änderungen mehr vornehmen. Für die Einzelprüfung übt jede Person, den Upload bis zur JSON-Datei zu verfolgen, die S3-Aufrufberechtigung von der Lambda-Rolle zu unterscheiden, `MatchConfidence` zu erklären, Wiederholungen zu begründen und anhand eines eigenen beobachteten Fehlers die betroffene Komponente zu bestimmen.
