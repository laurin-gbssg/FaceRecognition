# FaceRecognition

GBS · Modul 346 «Cloudlösungen konzipieren und realisieren»

Die Projektgruppe wendet die im Modul erarbeiteten AWS-Grundlagen auf einen gemeinsam betriebenen Dienst an. Die drei Mitglieder dokumentieren die Umsetzung und erklären sie in der anschliessenden Einzelprüfung.

Ein Foto im privaten S3-In-Bucket löst eine JavaScript-Funktion in AWS Lambda aus. Sie analysiert das Foto mit Amazon Rekognition `RecognizeCelebrities` und speichert die vollständige fachliche Antwort als JSON im privaten S3-Out-Bucket. Lambda und Testskript zeigen erkannte Persönlichkeiten mit `MatchConfidence` an.

**Projektstand.** Durchstich, Bildanalyse und Wiederholung wurden im Learner Lab in `us-east-1` mit `nodejs22.x` und `LabRole` ausgeführt. Die [Testprotokolle](docs/tests.md) enthalten tatsächliche Treffer, Fehlzuordnungen und JSON-Belege. Die [Abnahmeliste](docs/abnahme.md) zeigt die offenen Nachweise der Gruppe.

## Inbetriebnahme ab frischem Checkout

Voraussetzungen sind ein Linux-Client mit Git, Python 3.10 oder neuer, AWS CLI v2, Internetzugriff und ein gestartetes AWS Learner Lab. Übernehmt die temporären Lab-Zugangsdaten einschliesslich Session-Token in die Linux-Shell oder in das lokale AWS-Profil. Die Zugangsdaten gehören ausserhalb des Repositorys. Die Lab-Anmeldung ist einmal pro Sitzung erforderlich. Danach erledigt `init.py` die Installation.

```bash
git clone https://github.com/laurin-gbssg/FaceRecognition.git
cd FaceRecognition
python3 --version
aws --version
cp config/project.example.json config/project.local.json
mkdir -p images-local
```

Tragt die Werte der aktuellen Lab-Sitzung in `config/project.local.json` ein. Das Skript setzt die Region für jeden AWS-Aufruf explizit. Die Rolle muss zum aktiven Konto gehören und beim Lambda-Deployment tatsächlich verwendbar sein.

| Einstellung | Wert |
|---|---|
| `region` | Im geprüften Lab `us-east-1`. CloudFormation, S3, Lambda und Rekognition verwenden dieselbe Region. |
| `runtime` | Im geprüften Lab `nodejs22.x`. |
| `lambda_role_arn` | ARN der tatsächlichen Lambda-Ausführungsrolle im aktuellen Konto. Im geprüften Lab war das `LabRole`. |
| `stack_name` | Freier CloudFormation-Stackname im Konto und in dieser Region. Beginnt mit einem Buchstaben. |
| `in_bucket`, `out_bucket` | Zwei verschiedene Namen im gemeinsamen S3-Namensraum. Das Projekt verwendet 3–63 Kleinbuchstaben, Ziffern und Bindestriche. Beginnt und endet alphanumerisch. Wählt ein eindeutiges Teamkürzel mit Zufallssuffix. |
| `function_name` | Freier Lambda-Funktionsname mit bis zu 64 Buchstaben, Ziffern, Unterstrichen oder Bindestrichen. |

`aws sts get-caller-identity` mit der gewählten `--region` prüft die aktive Identität. Der Rollen-ARN kann lokal mit `aws iam get-role --role-name LabRole --query Role.Arn --output text` ermittelt werden, wenn das Lab die Abfrage erlaubt. Das tatsächliche Deployment und der anschliessende Lab-Lauf prüfen `iam:PassRole` und die Ausführungsrechte. Die [Architektur](docs/architektur.md) beschreibt die drei Berechtigungssichten.

Legt das zulässig verwendete JPEG oder PNG als `images-local/Porträt Test.jpg` ab oder ersetzt den Pfad im Aufruf. Bildvorschläge und erwartete Resultate stehen im [Testprotokoll](docs/tests.md). Die folgenden Befehle starten den fertigen Dienst aus dem Repository-Wurzelverzeichnis.

```bash
python3 -B scripts/init.py
python3 -B scripts/test.py 'images-local/Porträt Test.jpg'
```

Das Init-Skript gibt Stack-Status, In-Bucket, Out-Bucket, Lambda, Runtime und Modus aus. Der Test zeigt Lauf-ID, Upload, erwartetes Ergebnisobjekt und den lokalen Pfad `results/<Lauf-ID>.json`. Eine erfolgreiche Analyse zeigt die Namen mit `MatchConfidence` oder meldet «Analyse erfolgreich. Keine bekannten Persönlichkeiten erkannt.». Fehler enden mit Exitcode `1`. Fehler bei der Argumenteingabe enden mit Exitcode `2`.

Beide Skripte unterstützen `--config 'Pfad zur Konfiguration.json'`. Beim Test setzt `--timeout 240` das Zeitlimit für das Ergebnis in Sekunden. `--output-dir 'Test Ausgaben'` legt einen anderen lokalen Zielordner fest. Solche Ausgaben gehören ausserhalb von Git.

## Erster Durchstich und Wiederholung

Verwendet vor der ersten Analyse den Durchstichmodus. `init.py --mode smoke` lädt die minimale Funktion aus `lambda/durchstich.js`. Sie protokolliert den Upload-Schlüssel. Das Testskript prüft den zugehörigen CloudWatch-Eintrag. Erkennung, Out-Bucket-Schreibzugriff und JSON-Download folgen im Analysemodus.

```bash
python3 -B scripts/init.py --mode smoke
python3 -B scripts/test.py --mode smoke 'images-local/Porträt Test.jpg'
python3 -B scripts/init.py
```

Führt den letzten Init-Aufruf mit derselben Konfiguration erneut aus. Ein bereits aktueller Stack ist ein erfolgreiches Ergebnis. Nach einem korrigierbaren Fehler im Status `CREATE_FAILED` oder `UPDATE_FAILED` korrigiert ihr die Ursache und wiederholt denselben Aufruf. CloudFormation behält dabei erfolgreich bereitgestellte Ressourcen.

Führt den vollständigen Test zweimal mit derselben Datei aus. Beide Aufrufe müssen unterschiedliche Lauf-IDs, S3-Objekte und lokale Ergebnisse zeigen. Für den Versuch mit anderen Ressourcennamen verwendet ihr eine zweite `*.local.json` mit neuem Stacknamen und neuen Namen für beide Buckets und Lambda. So bleibt der erste Stack mit seinen Testdaten verfügbar. Haltet beide Konfigurationen und die tatsächlich erzeugten Ressourcen im [Testprotokoll](docs/tests.md) fest, soweit sie für die Abnahme nötig sind.

## Fehlerdiagnose

| Beobachtung | Prüfschritt |
|---|---|
| `ExpiredToken` oder keine aktive Identität | Lab-Sitzung prüfen, temporäre Daten samt Session-Token erneuern und `aws sts get-caller-identity` für die gewählte Region wiederholen. |
| `AccessDenied` bei Init | Den ausgegebenen Befehl für CloudFormation-Ereignisse verwenden. Die konkrete API-Aktion und die verwendete Lab-Identität prüfen. Bei Fehlern zu `PassRole` oder Vertrauen die konfigurierte Ausführungsrolle prüfen. |
| Name existiert bereits oder `HeadBucket` meldet `403` | Konto und erlaubte Region prüfen. `403` kann auf einen fremden Bucket oder fehlenden Zugriff deuten. Im Zweifelsfall einen eindeutigen freien Namen verwenden. Bestehende Fremdressourcen werden nicht übernommen. |
| Upload gelingt, Ergebnis bleibt aus | Den ausgegebenen S3-Schlüssel mit der Benachrichtigung im In-Bucket und den Lambda-Logs abgleichen. Mit `aws s3api get-bucket-notification-configuration` und `aws lambda get-policy` jeweils Region, Ziel-Funktion, Quell-Bucket und Quellkonto prüfen. |
| Lambda meldet Analyse- oder Schreibfehler | Den markierten Upload und die konkrete Fehlermeldung in CloudWatch suchen. Die Rolle auf `s3:GetObject`, `rekognition:RecognizeCelebrities` und `s3:PutObject` für die jeweiligen Ressourcen prüfen. Ein Fehler erzeugt keine erfolgreiche Analyseantwort. |
| `GetObject` meldet `403` während des Tests | Leserecht auf `results/` und `s3:ListBucket` für den Out-Bucket prüfen. Ohne Listenrecht kann S3 auch für ein noch nicht vorhandenes Objekt `403` zurückgeben. |

## Projektnachweise

- [Architektur, Datenfluss, Berechtigungen und technische Quellen](docs/architektur.md)
- [Testfälle, Wiederholungen und frischer Checkout](docs/tests.md)
- [Zeitplanung, Zuständigkeiten und Abnahme A1–C4](docs/abnahme.md)
- [KI-Nutzung pro Komponente](docs/ki-nutzung.md)
