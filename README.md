# FaceRecognition

GBS · Modul 346 «Cloudlösungen konzipieren und realisieren»

Ein Upload in den privaten S3-In-Bucket startet die Lambda-Funktion. Sie analysiert das Bild mit Amazon Rekognition `RecognizeCelebrities`, schreibt die vollständige fachliche Antwort als JSON in den privaten Out-Bucket und protokolliert Namen und `MatchConfidence`. Das Testskript zeigt dieselben Werte aus dem JSON an.

## Inbetriebnahme

Startet das AWS Learner Lab. Ihr braucht einen Linux-Client mit Git, Python ab 3.10 und AWS CLI v2. Übernehmt die temporären Lab-Zugangsdaten samt Session-Token in die aktuelle Shell oder ein lokales AWS-Profil.

```bash
git clone https://github.com/laurin-gbssg/FaceRecognition.git
cd FaceRecognition
cp config/project.example.json config/project.local.json
mkdir -p images-local
```

Tragt die Werte in `config/project.local.json` ein. Im geprüften Lab liefen `us-east-1`, `nodejs22.x` und `LabRole`.

| Einstellung | Wert |
|---|---|
| `region`, `runtime` | Im Lab verfügbare Region und Node.js-Runtime. |
| `lambda_role_arn` | ARN der bestehenden Lambda-Rolle. Bei erlaubtem IAM-Lesezugriff zeigt ihn `aws iam get-role --role-name LabRole --query Role.Arn --output text`. |
| `stack_name`, `function_name` | Freie Namen für CloudFormation und Lambda. |
| `in_bucket`, `out_bucket` | Zwei verschiedene freie S3-Namen mit 3–63 Kleinbuchstaben, Ziffern und Bindestrichen. Anfang und Ende sind alphanumerisch. |

Legt ein zulässig verwendetes JPEG oder PNG unter `images-local/` ab. Die [Testbilder](docs/tests.md#testbilder) enthalten geeignete Beispiele. Passt den Bildpfad an und führt im Repository-Wurzelverzeichnis aus:

```bash
python3 -B scripts/init.py
python3 -B scripts/test.py 'images-local/Jeff Bezos Einzelporträt.jpg'
```

Init gibt Stack, Bucketnamen, Funktion und Runtime aus. Der Test zeigt den S3-Schlüssel, die Namen mit `MatchConfidence` und den lokalen Pfad `results/<Lauf-ID>.json`. Ein erfolgreicher Lauf ohne bekannte Persönlichkeiten meldet Nulltreffer. Zugriffsfehler, ungültiges JSON und Timeout führen zu einem Fehlercode.

Beide Skripte unterstützen `--config`. Der Test erlaubt `--timeout` in Sekunden und `--output-dir`. Ein zweiter Init-Aufruf kann melden, dass der Stack bereits aktuell ist. Ein zweiter Test mit demselben Bild erzeugt einen eigenen Upload und ein eigenes Ergebnis. Für andere Bucket- und Funktionsnamen verwendet ihr eine zweite Konfiguration mit eigenem Stacknamen.

## Fehlerdiagnose

| Fehlerbild | Prüfschritt |
|---|---|
| `ExpiredToken` oder fehlende Identität | Lab-Zugangsdaten samt Session-Token erneuern. Mit `aws sts get-caller-identity` prüfen. |
| Zugriff verweigert oder Stackfehler | Die von Init ausgegebenen CloudFormation-Ereignisse abfragen. Aktion, Identität, `iam:PassRole` und Rolle prüfen. |
| Bucketname vergeben | Einen eindeutigen Namen im gemeinsamen S3-Namensraum wählen. Bei `403` im Bucket-Preflight auch Konto und Rechte prüfen. |
| Upload vorhanden, JSON fehlt | Den S3-Schlüssel im Lambda-Log suchen. In-Bucket-Trigger, Aufrufberechtigung und Ausführungsrolle prüfen. Der Test zeigt bei Downloadfehlern den Befehl zur Logabfrage. |

[Architektur und AWS-Quellen](docs/architektur.md) · [Erklärung für die Einzelprüfung](docs/architektur.md#einzelprüfung-am-6-januar) · [Lab-Tests](docs/tests.md) · [KI-Nutzung](docs/ki-nutzung.md) · [Abnahme](docs/abnahme.md)
