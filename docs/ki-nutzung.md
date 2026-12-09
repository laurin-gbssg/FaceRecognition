# KI-Nutzung pro Komponente

Stand 9. Dezember 2026. Codex erstellte und versionierte diese Projektfassung. Die Lab-Protokolle nennen Codex als ausführenden Agenten. Die Gruppe trägt bei der Übernahme den tatsächlich verwendeten Anteil, eigene Änderungen und belegte menschliche Prüfungen ein. Der Stand der Gruppenübernahme ist offen.

| Komponente und Datei | Tool | Zweck und Umfang der Hilfe | Tatsächlich übernommener Anteil | Eigene Anpassungen und Entscheidungen | Menschliche Prüfung mit Nachweis |
|---|---|---|---|---|---|
| Masterprompt und Ausgangsauftrag im Chat | Tool für frühere Erstellung offen, Codex in diesem Chat | Nutzerbriefing als Grundlage für Planung und Abnahme verwendet und mit dem Originalauftrag abgeglichen. Frühere KI-Beiträge am Masterprompt von der Gruppe ergänzen. | Übertragene Anforderungen im Entwurf sichtbar, endgültige Übernahme offen | Gruppenauftrag stammt aus dem Chat | Offen |
| Planung und Raster · `docs/abnahme.md` | Codex | Drei Doppelstunden, Rollenvorschlag, Abnahmeliste und Prüfvorbereitung entworfen | Offen | Teamrollen, Termine und echte Beiträge offen | Offen |
| Architektur · `docs/architektur.md` | Codex | Datenfluss, IaC-Variante, Berechtigungssichten und Zuordnung der Ergebnisse vorgeschlagen | Offen | Freigabe der Gruppe sowie Lab-Region, Runtime und Rolle offen | Offen |
| Lambda · `lambda/durchstich.js`, `lambda/index.js` | Codex | Minimale Funktion zur Protokollierung für den Durchstich sowie JavaScript-Code für S3-Records, Erkennung, Ausgabe, Fehler und Wiederholung erstellt | Offen | Offen | Offen |
| IaC · `infra/stack.json`, `config/project.example.json` | Codex | CloudFormation-Ressourcen, Parameter und Sicherheitskonfiguration erstellt | Offen | Offen | Offen |
| Init · `scripts/init.py`, `scripts/common.py` | Codex | CLI-Anbindung, Konfiguration, Deployment, Wiederholung und Diagnose erstellt | Offen | Offen | Offen |
| Test · `scripts/test.py`, `scripts/common.py` | Codex | Upload, Zuordnung, begrenztes Polling, JSON-Prüfung und Ausgabe erstellt | Offen | Offen | Offen |
| Dokumentation und Git-Dateien · `README.md`, `docs/`, `.gitignore`, `.gitattributes` | Codex | Anleitung, Nachweisstruktur und reproduktionsrelevante Git-Einstellungen erstellt | Offen | Offen | Offen |
| Diagramm · `docs/diagramme/datenfluss.svg` | Codex | Architekturdiagramm gezeichnet und beschriftet | Offen | Offen | Offen |
| Testplanung · `docs/tests.md` | Codex | Bildvorschläge recherchiert, Soll-Fälle und Nachweisfelder vorbereitet | Offen | Endgültige Bildwahl und Sollwerte offen | Offen |
| Lokale Prüfung und Fehlersuche · `docs/tests.md` | Codex | Lokale Codeprüfungen und Ersatzantworten für AWS verwendet. Diagnosehinweise dokumentiert. | Offen | Lab-Fehlersuche durch die Gruppe offen | Offen |
| Auftragsabgleich und GitHub-Einrichtung · `docs/abnahme.md`, Repository | Codex | Offiziellen GBS-Auftrag mit allen zehn Rasterkriterien gelesen. Private Repository-Einrichtung im Schulaccount und Anpassung der Projektfassung an den frühen Durchstich. | Auftragsabgleich in der Abnahmeliste dokumentiert, Übernahme durch die Gruppe offen | Repository-Account `laurin-gbssg` vorgegeben | Offen |
| Lab-Durchstich, echte Analysetests und Nachweise · `docs/tests.md`, `docs/nachweise/` | Codex | Deployment und Testbefehle auf Wunsch des Projektmitglieds ausgeführt. CLI-Ausgaben, CloudWatch-Ereignisse und JSON verglichen. Browser-Screenshots der aufgezeichneten CLI-Ausgaben erstellt. Fehlzuordnungen im Soll-Ist-Vergleich festgehalten. | Protokolle, Screenshots und Ergebnisse im Repository abgelegt. | Gruppenwiederholung und Entscheidungen offen. | Offen |

«Keine KI verwendet» wird erst nach Bestätigung der Gruppe für die betreffende Komponente eingetragen.
