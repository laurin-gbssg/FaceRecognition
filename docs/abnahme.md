# Abnahmestand

Grundlage ist der offizielle GBS-Projektauftrag 2026 für Modul 346. Abgabe ist Mittwoch, 23. Dezember 2026, 23:59 Uhr. Die schriftliche Einzelprüfung findet am Mittwoch, 6. Januar 2027, im Unterricht statt.

| Kriterium | Verlangter Nachweis | Datei oder Commit | Status | Noch nötige Handlung |
|---|---|---|---|---|
| A1 | Unabhängige Inbetriebnahme nach README ab frischem Checkout | [README](../README.md) · [frühere Lab-Installation](nachweise/lab-aufzeichnungen.md#init--neuanlage-mit-anderen-namen) | Offen. Der bisherige Lab-Beleg nutzt eine manuelle Konfiguration. | Ein Teammitglied prüft die aktuelle Anleitung im Lab ohne mündliche Hilfe und hält Stolperstellen fest. |
| A2 | Drei reale Fälle mit Screenshot, Person, Zeit, Ergebnis und Fazit | [TEAM-01](tests.md#team-01--einzelporträt-jeff-bezos) | Ein Gruppenlauf mit Screenshot belegt. | Zwei weitere Fälle samt Fazit protokollieren. |
| A3 | S3-Trigger, vollständiges JSON, Rechte und kommentierter Code | [Ressourcen](nachweise/ressourcen.md) · [JSON](nachweise/e2e-05.json) · [Lambda](../lambda/index.js) | AWS-Komponenten, Rechte und Ergebnis im Lab belegt. | Die Gruppe prüft und erklärt die drei Berechtigungssichten. |
| A4 | Automatischer Init und Test, Namensänderung und Wiederholung | [Lab-Protokolle](tests.md#installation-und-wiederholung) | Wiederholung und Namensänderung im bisherigen Ablauf im Lab belegt. Die neue Erstkonfiguration ist unter Ubuntu mit simulierten AWS-Aufrufen geprüft. | Die Gruppe belegt den aktuellen Standardablauf im Lab und wiederholt beide Skripte. |
| B1 | Aufgaben und Zeiten, reale Beiträge aller drei Mitglieder, Kontakt bei Problemen | [Doppelstunden](#drei-doppelstunden) · [TEAM-01](tests.md#team-01--einzelporträt-jeff-bezos) | Teamverteilung und Commit-Beiträge offen. | Zuständigkeiten bestätigen und persönliche Beiträge und allfällige Kontakte verlinken. |
| B2 | Früher Durchstich und regelmässige Commits im Projektzeitraum | [Durchstich](nachweise/durchstich.md) · [Git-Historie](https://github.com/laurin-gbssg/FaceRecognition/commits/main/) | Früher Lab-Durchstich belegt. Bisherige Commits stammen aus demselben Tag. | Weitere Projektetappen durch echte Commits der Gruppe dokumentieren. |
| C1 | Klarer Checkout, README und passende `.gitignore` | [README](../README.md) · [Git-Ausnahmen](../.gitignore) | Verzeichnisstruktur und lokale Git-Ausnahmen geprüft. | Abgabestand aus dem eigenen Klon prüfen. |
| C2 | Prägnantes Markdown mit Ausgangslage, Architektur, Nutzung, Tests und Quellen | [Architektur](architektur.md) · [Tests](tests.md) | Dokumentation vorhanden. | Eigene Prüfergebnisse eintragen und final gegenlesen. |
| C3 | Geeignete, verständliche und auf A4 lesbare Darstellungen | [Diagramm](architektur.md) · [Terminal-Screenshot](tests.md#team-01--einzelporträt-jeff-bezos) | Diagramm im A4-Format geprüft. | Zwei Screenshots ergänzen. Alle Darstellungen auf Platzierung, Form, A4-Lesbarkeit, Verständlichkeit, Aussage, Begleittext und Übereinstimmung mit dem Lauf prüfen. |
| C4 | KI-Tool, Umfang, Übernahme, Anpassung und Prüfung je Komponente | [Offenlegung](ki-nutzung.md) | Codex, Claude und der erste menschliche Test sind erfasst. | Jede Person ergänzt tatsächliche Übernahmen, Anpassungen und Prüfungen. |

## Drei Doppelstunden

| Doppelstunde | Aufgabe | Nachweis |
|---|---|---|
| 1 | Infrastruktur, Lambda und Test/Dokumentation den drei Personen zuordnen. Lab-Vorgaben und Durchstich nachvollziehen. | Teamnamen, Zuständigkeiten, erster eigener Beitrag und Lab-Protokoll. |
| 2 | Erkennung, JSON und Testablauf im Team prüfen. Beiträge einer anderen Person erklären und überprüfen. | Eigene Commits, durchgeführte Reviews und verlinkte Testläufe. |
| 3 | Unabhängige README-Probe und eigene End-to-End-Tests durchführen. Quellen und KI-Nutzung abschliessen. | Screenshots, Fazits, belegte Prüfungen und freigegebener Abgabestand. |

Vorgeschlagene Beiträge zur Bestätigung durch die Gruppe:

| Verantwortung | Ergebnis und Nachweis | Abhängigkeit und Zeitpunkt |
|---|---|---|
| Infrastruktur | Initialisierung und Wiederholung dokumentieren. Eigene Änderung an Konfiguration, Anleitung oder Diagnose mit Commit belegen. | Lab-Zugang, Doppelstunden 1–2. |
| Lambda | Trigger, Lambda-Rolle und JSON im Lab verifizieren. Eigene Änderung oder nachvollziehbare Überarbeitung mit Commit belegen. | Laufender Stack, Doppelstunde 2. |
| Test und Dokumentation | Zwei weitere Bildfälle mit Terminal-Screenshots und Fazit protokollieren. Eigener Commit mit Tests und Dokumentation. | Erfolgreicher Upload und Analyse, Doppelstunden 2–3. |

Bei einem Lab-Blocker hält die Gruppe Befehl, bereinigte Fehlermeldung und konkrete Frage fest und kontaktiert früh die Lehrperson. Die Gruppe prüft den Lesezugriff von `frm1971` und sendet den Repository-Link selbst per Teams.
