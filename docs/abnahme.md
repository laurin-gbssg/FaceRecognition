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
| A1 | Unabhängige Inbetriebnahme ab frischem Checkout allein nach README | [README](../README.md), [frische Lab-Neuanlage aus GitHub-Klon](nachweise/renamed-init.txt) | Technische Probe durch Codex belegt. Unabhängige menschliche Probe offen. | Eine unabhängige Person folgt der Anleitung, protokolliert und wiederholt nötige Schritte. |
| A2 | Drei reale Testfälle mit Screenshots, Ergebnissen, Testperson, Zeitpunkt und Fazit | [Echte Lab-Analysen und Soll-Ist-Vergleiche](tests.md#reale-läufe-im-learner-lab) | Mehrere echte Codex-Läufe mit Screenshot, Zeit und JSON belegt. Teamläufe offen. | Die Gruppe führt ihre End-to-End-Läufe selbst aus und ergänzt ihre Nachweise. |
| A3 | Funktionierende AWS-Komponenten, Trigger, vollständiges JSON, Rechte und dokumentierter Code | [Lambda](../lambda/index.js), [Stack](../infra/stack.json), [Ressourcenkontrolle](nachweise/ressourcen.md), [Rekognition-JSON](nachweise/e2e-05.json) | Technische Funktion und tatsächliche Lab-Konfiguration belegt. | Team prüft und erklärt die drei Berechtigungssichten und die beobachtete Fehlzuordnung. |
| A4 | Init und Test automatisch, Namen parametriert, beide Skripte wiederholt erfolgreich | [Init](../scripts/init.py), [Test](../scripts/test.py), [LAB-02–04](tests.md) | Lab-Nachweis für Wiederholung, andere Komponentennamen und einen Bildpfad mit Leerzeichen liegt vor. | Die Gruppe prüft die Läufe und ihre eigenen Skriptaufrufe. |
| B1 | Beiträge aller drei Mitglieder, Zeitplanung und bei Bedarf Lehrpersonenkontakt | [Drei Doppelstunden](abnahme.md), Commit-IDs offen | Offen | Personen, Zusagen und Reviews eintragen, eigene Commits verlinken, einen erfolgten Kontakt dokumentieren. |
| B2 | Früher technischer Durchstich und regelmässige echte Commits | [`c871f0f`: Durchstich](https://github.com/laurin-gbssg/FaceRecognition/commit/c871f0f78e9f7fbcbf964f9b13c0e0d03045a691), [Lab-Protokoll](nachweise/durchstich.md), [`e6b92a9`: Erkennung](https://github.com/laurin-gbssg/FaceRecognition/commit/e6b92a953a5fb43f8bfad3c34890b558fb76b0b0), [`30c5907`: Testablauf](https://github.com/laurin-gbssg/FaceRecognition/commit/30c590743bd5155d4c06ae352972a7864e83b927) | Früher Lab-Durchstich und aufeinanderfolgende technische Codex-Commits belegt. | Regelmässige individuelle Commits der Gruppe über ihren tatsächlichen Projektzeitraum ergänzen. |
| C1 | Konsistente Struktur, README, `.gitignore` und relativ erreichbare Dateien | [README](../README.md), [Git-Ausnahmen](../.gitignore), [Git-Dateiattribute](../.gitattributes) | Technisch im frischen GitHub-Checkout geprüft. | Die Gruppe kontrolliert den Abgabestand aus einem eigenen frischen Checkout. |
| C2 | Markdown zu Ausgangslage, Architektur, Inbetriebnahme, Tests, Fehlern, Quellen und KI | [README](../README.md), [Architektur](architektur.md), [Tests](tests.md), [KI-Nutzung](ki-nutzung.md) | Anleitung, Quellen, Lab-Werte und echte Ergebnisse vorhanden. | Die Gruppe ergänzt ihre eigenen Protokolle und prüft die finale README. |
| C3 | Darstellungen erfüllen alle sieben Rasterpunkte und sind auf A4 lesbar | [Diagramm](diagramme/datenfluss.svg), [CLI-Screenshots](tests.md#reale-läufe-im-learner-lab) | Diagramm und Beispiel einer echten CLI-Aufzeichnung lokal auf A4 geprüft. | Sieben Punkte unten anhand des vollständigen Abgabestands und der eigenen Screenshots bestätigen. |
| C4 | KI-Offenlegung pro Komponente, tatsächliche Übernahme, eigene Anpassungen und Prüfung | [KI-Nutzung](ki-nutzung.md) | Codex-Entwurf erfasst, Gruppenprüfung offen | Nur tatsächlich Übernommenes eintragen, eigene Entscheidungen und Prüfnachweise verlinken. |

## Sieben Prüfpunkte für C3

| Rasterpunkt | Technische Prüfung durch Codex |
|---|---|
| 1. Platzierung | Das Diagramm steht am Anfang der Architektur. Screenshots folgen dem Soll-Ist-Vergleich ihres jeweiligen Laufs. |
| 2. Darstellungsform | Pfeile zeigen den Datenfluss, Tabellen vergleichen Rechte und Prüfschritte, Screenshots zeigen die aufgezeichnete CLI-Ausgabe. |
| 3. Kontrast und A4 | Das Diagramm und eine repräsentative CLI-Aufzeichnung wurden lokal auf A4 geprüft. Die Gruppe prüft die Druckvorschau der vollständigen Abgabe. |
| 4. Inhaltliche Verständlichkeit | Beschriftungen verwenden S3-In-Bucket, Lambda, Rekognition, S3-Out-Bucket und CloudWatch. Die realen Testausgaben enthalten Lauf-ID, Aufruf und Ergebnis. |
| 5. Konkrete Aussage | Das Diagramm zeigt die Trigger-Richtung. Jede Testabbildung belegt einen zugeordneten Lauf und sein Ergebnis. |
| 6. Erklärung im Text | Diagramm und Screenshots haben einen Begleittext mit der relevanten Aussage. |
| 7. Übereinstimmung mit dem Projekt | Trigger und Ressourcen wurden mit AWS abgeglichen. Die S3-Schlüssel und Treffer der Testausgaben stimmen mit JSON und CloudWatch überein. |

## Abgabe und Einzelprüfung

Die Gruppe lädt `frm1971` in GitLab oder GitHub ein, prüft Leserechte und schickt den Repository-Link per Teams. Nach dem Abgabetermin keine Änderungen mehr vornehmen. Für die Einzelprüfung übt jede Person, den Upload bis zur JSON-Datei zu verfolgen, die S3-Aufrufberechtigung von der Lambda-Rolle zu unterscheiden, `MatchConfidence` zu erklären, Wiederholungen zu begründen und anhand eines eigenen beobachteten Fehlers die betroffene Komponente zu bestimmen.
