# Abnahmestand

Grundlage ist das Bewertungsraster in Abschnitt 2 des GBS-Projektauftrags 2026, Seiten 4–6. Ziel ist Gütestufe 3 in allen zehn Kriterien. Abgabe ist Mittwoch, 23. Dezember 2026, 23:59 Uhr. Die schriftliche Einzelprüfung findet am Mittwoch, 6. Januar 2027, im Unterricht statt.

Laurin und Nicolas arbeiten zu zweit. Am 9. Dezember 2026 hat Laurin bestätigt, dass die Lehrperson die Zweiergruppe erlaubt hat.

## Was für Gütestufe 3 noch fehlt

1. **Ein Lab-Termin für A1, A2 und A4.** Ein Teammitglied folgt der [README](../README.md#inbetriebnahme) ab frischem Klon ohne mündliche Hilfe. Es führt Init zweimal aus und testet das Standardporträt zweimal. Beim ersten Init im frischen Lab erwarten wir neue Ressourcen. Beim zweiten bleiben die Namen gleich. Die beiden Bildtests liefern unterschiedliche Lauf-IDs und JSON-Dateien. Für A2 fehlt noch das Mehrpersonenbild mit Terminal-Screenshot und Fazit. [Befehle und Vorlage](tests.md#gruppenläufe-erfassen)
2. **Teamarbeit für B1 und B2.** Bestätigt eure Zuständigkeiten und macht die tatsächlichen Beiträge mit eigenen Commits sichtbar. Die vorhandene Git-Historie belegt mehrere technische Etappen desselben Tages.
3. **Abgabestand für C2 bis C4.** Prüft die endgültige Dokumentation und alle Screenshots in GitHub und in der A4-Druckvorschau. Ergänzt bei jeder Komponente, was ihr tatsächlich übernommen, angepasst und geprüft habt. [KI-Offenlegung](ki-nutzung.md)

## Raster

| Kriterium | Verlangter Nachweis | Datei oder Commit | Status | Noch nötige Handlung |
|---|---|---|---|---|
| A1 | Unabhängige Inbetriebnahme nach README ab frischem Checkout | [README](../README.md) · [frühere Lab-Installation](nachweise/lab-aufzeichnungen.md#init--neuanlage-mit-anderen-namen) | Offen. Der bisherige Lab-Beleg nutzt eine manuelle Konfiguration. | Ein Teammitglied prüft die aktuelle Anleitung im Lab ohne mündliche Hilfe und hält Stolperstellen fest. |
| A2 | Drei reale Fälle mit Screenshot, Person, Zeit, Ergebnis und Fazit | [TEAM-01](tests.md#team-01--einzelporträt-jeff-bezos) · [TEAM-02](tests.md#team-02--nulltreffer) | Zwei Gruppenläufe mit Screenshots belegt. | Mehrpersonenbild mit echtem Screenshot und Fazit protokollieren. [TEAM-03](tests.md#offene-testfälle) |
| A3 | Buckets, Node.js-Lambda, Trigger, vollständiges JSON, korrekte Rechte und kommentierter Code mit Quelle, Autor und Datum | [Ressourcen](nachweise/ressourcen.md) · [CloudWatch-Abgleich](nachweise/ressourcen.md#gleiche-ergebnisse-in-cloudwatch-json-und-testkonsole) · [Lambda](../lambda/index.js) | AWS-Komponenten, Rechte, JSON und passende Lambda-Logs im Lab belegt. | Die Gruppe prüft und erklärt die drei Berechtigungssichten. |
| A4 | Automatischer Init und Test, Namensänderung und Wiederholung | [Lab-Protokolle](tests.md#installation-und-wiederholung) | Wiederholung und Namensänderung im bisherigen Ablauf im Lab belegt. Die neue Erstkonfiguration ist unter Ubuntu mit simulierten AWS-Aufrufen geprüft. | Die Gruppe belegt den aktuellen Standardablauf im Lab und wiederholt beide Skripte. |
| B1 | Aufgaben und Zeiten, reale Beiträge aller Mitglieder, Kontakt bei Problemen | [Doppelstunden und Aufgaben](#drei-doppelstunden) · [TEAM-01](tests.md#team-01--einzelporträt-jeff-bezos) | Zweiergruppe laut Laurin freigegeben. Bestätigte Zuständigkeiten und persönliche Commits sind offen. | Aufgaben und eigene Beiträge dokumentieren. |
| B2 | Früher Durchstich mit Skripten, minimaler Lambda und Deployment. Regelmässige Commits | [Durchstich](nachweise/durchstich.md) · [Git-Historie](https://github.com/laurin-gbssg/FaceRecognition/commits/main/) | Erster Commit und Lab-Durchstich am 9. Dezember. Das liegt vor der letzten Woche. Bisherige Commits stammen vom selben Tag. | Weitere Projektetappen durch echte Commits der Gruppe dokumentieren. |
| C1 | Wartbare Struktur, README und passende `.gitignore` | [README](../README.md) · [.gitignore](../.gitignore) | Struktur und Git-Ausnahmen im frischen Klon geprüft. | Abgabestand aus dem eigenen Klon prüfen. |
| C2 | Prägnantes Markdown mit Ausgangslage, Architektur, Nutzung, Tests und Quellen | [Architektur](architektur.md) · [Tests](tests.md) | Dokumentation und relative Links geprüft. | Eigene Prüfergebnisse eintragen und final gegenlesen. |
| C3 | Alle sieben Anforderungen an Grafiken, Bilder und Tabellen | [Darstellungsprüfung](#darstellungsprüfung-c3) | Diagramm, Tabellen und die Screenshots für TEAM-01 und TEAM-02 im GitHub-Markdown und in der A4-Vorschau geprüft. | TEAM-03 ergänzen, mit dem Testprotokoll abgleichen und im GitHub-Rendering und auf A4 prüfen. |
| C4 | KI-Tool, Umfang, Übernahme, Anpassung und Prüfung je Komponente | [Offenlegung](ki-nutzung.md) | Codex, Claude und der erste menschliche Test sind erfasst. | Jede Person ergänzt tatsächliche Übernahmen, Anpassungen und Prüfungen. |

## Drei Doppelstunden

| Doppelstunde | Aufgabe | Nachweis |
|---|---|---|
| 1 | Team und Zuständigkeiten klären. Lab-Vorgaben und Durchstich nachvollziehen. | Bestätigte Zuständigkeiten, erster eigener Beitrag und Lab-Protokoll. |
| 2 | Erkennung, JSON und Testablauf im Team prüfen. Beiträge einer anderen Person erklären und überprüfen. | Eigene Commits, durchgeführte Reviews und verlinkte Testläufe. |
| 3 | Unabhängige README-Probe und eigene End-to-End-Tests durchführen. Quellen und KI-Nutzung abschliessen. | Screenshots, Fazits, belegte Prüfungen und freigegebener Abgabestand. |

Vorgeschlagene Beiträge zur Bestätigung durch die Gruppe:

| Person | Vorgeschlagene Aufgabe | Ergebnis und Nachweis |
|---|---|---|
| Laurin | Nulltreffer im Lab testen, Lambda-Logs mit dem Ergebnis vergleichen und den Test prüfen. | [Einzelporträt](tests.md#team-01--einzelporträt-jeff-bezos) und [Nulltreffer](tests.md#team-02--nulltreffer) sind erfasst. Eigener Commit mit dokumentierter Prüfung oder Verbesserung offen. |
| Nicolas | README ab frischem Klon ohne mündliche Hilfe prüfen. Init und Standardtest wiederholen, anschliessend den Mehrpersonenfall testen. | Eigener Commit mit Installationsprotokoll, Terminal-Screenshot, Fazit und allfälliger README-Korrektur. Voraussetzung ist ein laufendes Lab. |

Beide erklären einander den Datenfluss, beide Skripte und die Berechtigungen. Jede Person ergänzt ihre tatsächlichen Beiträge und Prüfungen in der KI-Offenlegung.

Bei einem Lab-Blocker hält die Gruppe Befehl, bereinigte Fehlermeldung und konkrete Frage fest und kontaktiert früh die Lehrperson. Die Gruppe prüft den Lesezugriff von `frm1971` und sendet den Repository-Link selbst per Teams.

## Darstellungsprüfung C3

| Punkt aus dem PDF | Prüfstelle im Repository |
|---|---|
| Platzierung | Das Diagramm steht am Anfang der Architektur. Der Terminal-Screenshot steht beim zugehörigen Testfall. |
| Darstellungsform | Das Diagramm zeigt den Datenfluss. Tabellen vergleichen Rechte und Soll-Ist-Ergebnisse. Der Screenshot zeigt die Konsolenausgabe. |
| Kontrast und A4-Lesbarkeit | Codex prüfte das GitHub-Markdown-Rendering und die A4-Druckvorschau für das Diagramm, TEAM-01 und TEAM-02. Beschriftungen, Befehle, Lauf-IDs und Ergebnisse sind lesbar. Die Prüfung von TEAM-03 folgt mit dem Screenshot. |
| Verständlichkeit | Das Diagramm nennt die beteiligten AWS-Dienste. Der Testfall erklärt Eingabe und Ausgabe. |
| Aussage | Das Diagramm zeigt den Weg bis zur JSON-Datei. Der Screenshot belegt ein konkretes Ergebnis. |
| Begleittext | Die Architektur beschreibt den Ablauf unter der Grafik. Der Alternativtext zum Screenshot erklärt, welche Angaben zu sehen sind. |
| Kontext | Diagramm und Rechte-Tabelle mit der CloudFormation-Vorlage vergleichen. Jeden Screenshot über Lauf-ID mit dem richtigen Protokoll abgleichen. |

## Abgabe

- [x] Zweiergruppe mit der Lehrperson klären. Laut Laurin freigegeben.
- [ ] Zuständigkeiten festhalten und eigene Beiträge verlinken.
- [ ] `frm1971` einladen und den Zugriff prüfen. Das Repository ist öffentlich lesbar. Die Einladung der Lehrperson ist offen.
- [ ] GitHub-Link in Teams selbst an die Lehrperson senden. Nach dem 23. Dezember 2026, 23:59 Uhr, keine Änderungen mehr am Abgabestand vornehmen.
- [ ] Für die schriftliche Einzelprüfung am 6. Januar kann jede Person den Datenfluss, die Rechte, beide Skripte und einen echten Test erklären. [Prüfungsfragen zum Projekt](architektur.md#einzelprüfung-am-6-januar)
