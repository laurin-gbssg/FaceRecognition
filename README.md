# FaceRecognition

GBS-Modul 346: Ein Fotoupload löst im AWS Learner Lab eine Promi-Erkennung mit Amazon Rekognition aus.

```mermaid
flowchart LR
  T[test.sh] -->|Foto| I[(S3 In-Bucket)] -->|Ereignis| L[Lambda] <--> R[Rekognition]
  L -->|JSON| O[(S3 Out-Bucket)] -->|Namen und MatchConfidence| T
```

## Inbetriebnahme

Startet das AWS Learner Lab und wartet auf den grünen AWS-Status. Ihr braucht Linux (auch WSL mit Ubuntu), Git und AWS CLI v2. Die Skripte lesen JSON mit `jq`, das der erste Befehl installiert. Im Terminal des Learner Labs ist `jq` schon vorhanden, dort entfällt die erste Zeile. Übernehmt unter **AWS Details → AWS CLI → Show** die drei temporären Lab-Werte aus dem Block `[default]` in `~/.aws/credentials` unter Linux. Falls dort bereits ein `[default]`-Profil existiert, aktualisiert seine drei Werte im selben Abschnitt. Führt alle Projektbefehle im gleichen Linux-Terminal aus.

```bash
sudo apt install -y jq
git clone https://github.com/laurin-gbssg/FaceRecognition.git
cd FaceRecognition
aws sts get-caller-identity --region us-east-1
bash scripts/init.sh
bash scripts/test.sh
```

Init verwendet `us-east-1` und `nodejs22.x`, liest die vorhandene `LabRole` aus und speichert die Rollenkonfiguration und die Ressourcennamen in `config/project.local.json`. Es gibt Stack, Bucketnamen, Funktion und Runtime aus. Der Test verwendet das mitgelieferte Bezos-Porträt. Erwartet sind der Name Jeff Bezos mit `MatchConfidence` und der lokale Pfad `results/<Lauf-ID>.json`.

## Weitere Bilder und Wiederholung

```bash
bash scripts/test.sh testbilder/ohne-gesichter.png
bash scripts/test.sh testbilder/bezos-und-sanchez.jpg
```

Beim ersten Bild meldet der Test eine erfolgreiche Analyse ohne Treffer. Beim zweiten erwarten wir Jeff Bezos und Lauren Sánchez. Rekognition lieferte im dokumentierten Lauf die Namensform «Laura Sánchez». Für eigene zulässige JPEG- oder PNG-Bilder gebt den Dateipfad an. Setzt Pfade mit Leerzeichen in Anführungszeichen. Zugriff, Timeout und ungültige Ergebnisse führen bei Fehlern zu einem Nicht-Null-Exitcode. [Bildquellen und Ergebnisse](docs/tests.md#testbilder)

Ein zweiter Init-Aufruf mit derselben Konfiguration kann melden, dass der Stack bereits aktuell ist. Ein zweiter Test mit demselben Bild erzeugt einen eigenen Upload und eine eigene JSON-Datei.

## Eigene Konfiguration

Wenn das Lab das Auslesen von `LabRole` einschränkt oder ihr andere Einstellungen braucht, kopiert `config/project.example.json` nach `config/project.local.json` und passt die Werte an. Bei einem bereits installierten Stack verwendet ihr für neue Namen eine zweite Datei mit eigenem Stacknamen. Übergebt diese Datei beiden Skripten mit `--config`.

| Einstellung | Wert |
|---|---|
| `region`, `runtime` | Im Lab verfügbare Region und Node.js-Runtime. |
| `lambda_role_arn` | ARN der bestehenden Lambda-Rolle. Bei erlaubtem IAM-Lesezugriff zeigt ihn `aws iam get-role --role-name LabRole --query Role.Arn --output text`. |
| `stack_name`, `function_name` | Freie Namen für CloudFormation und Lambda. |
| `in_bucket`, `out_bucket` | Zwei verschiedene freie S3-Namen mit 3–63 Kleinbuchstaben, Ziffern und Bindestrichen. Anfang und Ende sind alphanumerisch. |

Der Test erlaubt `--timeout` in Sekunden und `--output-dir` für die heruntergeladene Datei.

## Fehlerdiagnose

| Fehlerbild | Prüfschritt |
|---|---|
| `ExpiredToken` oder `InvalidClientTokenId` | Alle drei Lab-Werte aktualisieren. Bei falscher Identität auch bestehende `AWS_*`-Variablen oder ein aktives `AWS_PROFILE` prüfen. Danach `aws sts get-caller-identity --region us-east-1` wiederholen. |
| `InvalidAccessKeyId` nach `aws configure` | `aws configure` fragt den Session Token nicht ab. Den ganzen Block `[default]` inklusive `aws_session_token` in `~/.aws/credentials` einfügen. |
| `Permission denied` beim Speichern von `~/.aws/credentials` | Ordner und Datei sind schreibgeschützt. `chmod u+w ~/.aws ~/.aws/credentials` ausführen und die drei Werte erneut eintragen. |
| Zugriff verweigert oder Stackfehler | Die von Init ausgegebenen CloudFormation-Ereignisse abfragen. Aktion, Identität, `iam:PassRole` und Rolle prüfen. |
| Bucketname vergeben | Einen eindeutigen Namen im gemeinsamen S3-Namensraum wählen. Bei `403` im Bucket-Preflight auch Konto und Rechte prüfen. |
| Upload vorhanden, JSON fehlt | Den S3-Schlüssel im Lambda-Log suchen. In-Bucket-Trigger, Aufrufberechtigung und Ausführungsrolle prüfen. Der Test zeigt bei Downloadfehlern den Befehl zur Logabfrage. |

[Architektur und AWS-Quellen](docs/architektur.md) · [Erklärung für die Einzelprüfung](docs/architektur.md#einzelprüfung-am-6-januar) · [Lab-Tests](docs/tests.md) · [KI-Nutzung](docs/ki-nutzung.md) · [Projektorganisation](docs/abnahme.md)
