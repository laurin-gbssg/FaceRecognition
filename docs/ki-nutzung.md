# KI-Nutzung

Codex erstellte und versionierte die technische Fassung und führte die ausgewiesenen Lab-Läufe aus. Claude lieferte über das Projektmitglied Rückmeldungen zu Code und Dokumentation. Codex setzte die Straffung um. Die Gruppe ergänzt ihre tatsächlichen Übernahmen, Änderungen und Prüfungen mit Datum oder Commit-Link.

| Komponente | Tool und Umfang | Übernahme im Repository | Eigene Anpassungen und menschliche Prüfung |
|---|---|---|---|
| Masterprompt und Planung | Codex glich die Chat-Vorgaben mit dem GBS-Auftrag ab. Frühere KI-Nutzung am Masterprompt ergänzt die Gruppe. | Anforderungen und Abnahmeliste aufgenommen. | Teamplanung und frühere KI-Hilfe ergänzen. |
| Architektur, Diagramm und Infrastruktur | Codex entwarf Datenfluss, Rechte, Diagramm, CloudFormation und Konfiguration. | Diagramm und Vorlage versioniert. | Eigene Architekturentscheide und Prüfung ergänzen. |
| Lambda | Codex erstellte S3-Ereignisverarbeitung, Erkennung und JSON-Ausgabe. | Analyse-Handler versioniert. Der Minimal-Handler liegt im Durchstich-Commit. | Änderungen und Review der Gruppe ergänzen. |
| Init und Test (`scripts/init.py`, `scripts/test.py`) | Codex erstellte die Skripte und ergänzte automatische Lab-Konfiguration und ein Standardtestbild. | Beide Skripte versioniert. | Eigene Änderungen, Prüfläufe und Commits ergänzen. |
| Dokumentation | Codex erstellte und straffte die Markdown-Seiten und ergänzte eine Prüfungserklärung. Claude gab Hinweise zu Prägnanz, Code und Nachweisform. | Gestraffte Dokumentation und Erklärung versioniert. | Eigenes Lektorat und A4-Prüfung ergänzen. |
| Lab-Tests und Fehlersuche (`testbilder/`, `docs/tests.md`) | Codex führte Lab-Läufe und den direkten Rekognition-Vergleich aus, verglich JSON, Schlüssel und Logs, wählte zwei lizenzierte Fotos aus und erstellte das Nulltreffer-Bild. | CLI-Aufzeichnungen, ausgewählte JSON-Belege und drei Testbilder mit Quellenangaben versioniert. | Eigene Lab-Läufe mit Namen, Screenshots und Fazits ergänzen. |

Bei einer Komponente ohne KI setzt die Gruppe nach Prüfung den Vermerk «Keine KI verwendet».

Am 9. Dezember 2026 führte ein Projektmitglied am Terminalkonto `laurin` den Lauf [TEAM-01](tests.md#team-01--einzelporträt-jeff-bezos) selbst aus und lieferte den Terminal-Screenshot. Codex verglich die Ausgabe mit der lokal heruntergeladenen JSON-Datei und formulierte den Protokolleintrag.
