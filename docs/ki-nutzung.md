# KI-Nutzung

Codex erstellte und versionierte die technische Fassung und führte die ausgewiesenen Lab-Läufe aus. Claude lieferte über das Projektmitglied Rückmeldungen zu Code und Dokumentation. Codex setzte die Straffung um. Die Gruppe ergänzt ihre tatsächlichen Übernahmen, Änderungen und Prüfungen mit Datum oder Commit-Link.

| Komponente | Tool und Umfang | Übernahme im Repository | Eigene Anpassungen und menschliche Prüfung |
|---|---|---|---|
| Masterprompt und Planung (`docs/abnahme.md`) | Codex glich die Chat-Vorgaben mit dem GBS-Auftrag ab. | Raster, Etappenvorschlag und Übersicht über die offenen Nachweise übernommen. | Teamplanung und frühere KI-Hilfe am Masterprompt ergänzen. |
| Architektur und Diagramm (`docs/architektur.md`, `docs/diagramme/datenfluss.svg`) | Codex entwarf den Datenfluss, die Aufrufberechtigung und das Diagramm. | Architekturtext und SVG versioniert. | Eigene Entscheide und Darstellungsprüfung ergänzen. |
| Infrastruktur (`infra/stack.json`, `config/project.example.json`) | Codex definierte CloudFormation-Ressourcen und Beispielwerte. | Vorlage für zwei Buckets, Trigger, Lambda und Aufrufberechtigung versioniert. | Änderungen und eigene Ressourcenkontrolle ergänzen. |
| Lambda (`lambda/index.js`) | Codex erstellte S3-Ereignisverarbeitung, Erkennung und JSON-Ausgabe. | Analyse-Handler versioniert. Der Minimal-Handler liegt im Durchstich-Commit. | Änderungen und Review der Gruppe ergänzen. |
| Init und Test (`scripts/init.py`, `scripts/test.py`) | Codex erstellte die Skripte und ergänzte automatische Lab-Konfiguration und ein Standardtestbild. | Beide Skripte versioniert. | Eigene Änderungen, Prüfläufe und Commits ergänzen. |
| Dokumentation (`README.md`, `docs/`) | Codex erstellte und straffte die Markdown-Seiten. Claude gab über das Projektmitglied Hinweise zu Prägnanz, Code und Nachweisform. | Markdown-Einstieg, Prüfungserklärung und einfache Protokollvorlage versioniert. | Eigenes Lektorat mit Datum oder Commit ergänzen. |
| Lab-Tests und Fehlersuche (`testbilder/`, `docs/tests.md`) | Codex führte Lab-Läufe und den direkten Rekognition-Vergleich aus, verglich JSON, Schlüssel und Logs, wählte zwei lizenzierte Fotos aus und erstellte das Nulltreffer-Bild. | CLI-Aufzeichnungen, ausgewählte JSON-Belege und drei Testbilder mit Quellenangaben versioniert. | Eigene Lab-Läufe mit Namen, Screenshots und Fazits ergänzen. |

Bei einer Komponente ohne KI setzt die Gruppe nach Prüfung den Vermerk «Keine KI verwendet».

Am 9. Dezember 2026 führte ein Projektmitglied am Terminalkonto `laurin` den Lauf [TEAM-01](tests.md#team-01--einzelporträt-jeff-bezos) selbst aus und lieferte den Terminal-Screenshot. Codex verglich die Ausgabe mit der lokal heruntergeladenen JSON-Datei und formulierte den Protokolleintrag.

Laurin führte am gleichen Tag auch [TEAM-02](tests.md#team-02--nulltreffer) selbst aus und lieferte das Originalbild der Terminalausgabe. Codex glich den Screenshot mit dem S3-Schlüssel und der lokal heruntergeladenen JSON-Datei ab und formulierte den Testeintrag. Screenshot und JSON wurden bytegleich übernommen.

Laurin lieferte den Terminal-Screenshot für [TEAM-03](tests.md#team-03--mehrpersonenbild) aus dem Terminalkonto `laurin`. Codex verglich Lauf-ID, S3-Ergebnisschlüssel, Treffer und `MatchConfidence` mit der lokalen JSON-Datei und ergänzte den Protokolleintrag. Screenshot und JSON wurden bytegleich übernommen.
