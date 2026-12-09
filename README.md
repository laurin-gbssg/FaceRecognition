# FaceRecognition

GBS · Modul 346 «Cloudlösungen konzipieren und realisieren»

Der erste Meilenstein prüft die Strecke vom Linux-Client über den S3-In-Bucket bis zum automatischen Lambda-Aufruf. Das Init-Skript installiert einen CloudFormation-Stack mit zwei privaten S3-Buckets und der minimalen Lambda-Funktion. Das Testskript lädt ein Foto hoch und sucht dessen Schlüssel im CloudWatch-Log. Die Funktion protokolliert in dieser Etappe nur den Aufruf. Erkennung und JSON-Ausgabe folgen nach dem Lab-Durchstich.

## Durchstich im AWS Learner Lab

Voraussetzungen sind ein Linux-Client mit Git, Python ab 3.10 und AWS CLI v2, ein gestartetes Learner Lab und die temporären Lab-Zugangsdaten einschliesslich Session-Token im lokalen AWS-Profil oder in der Shell. Prüft die für eure Sitzung erlaubte Region, Node.js-Runtime und Lambda-Ausführungsrolle. Das Init-Skript erstellt keine IAM-Rolle.

```bash
git clone https://github.com/laurin-gbssg/FaceRecognition.git
cd FaceRecognition
cp config/project.example.json config/project.local.json
mkdir -p images-local
```

In `config/project.local.json` tragt ihr Region, Runtime und den ARN der verwendbaren Lambda-Ausführungsrolle ein. Wählt freie Namen für den Stack und die Funktion sowie zwei verschiedene verfügbare S3-Bucketnamen. Für die Buckets verwendet das Projekt 3 bis 63 Kleinbuchstaben, Ziffern und Bindestriche. Die Namen beginnen und enden mit einem Buchstaben oder einer Ziffer.

Legt ein eigenes oder zulässig verwendetes JPEG oder PNG in `images-local/` ab und ersetzt den Dateinamen im Testaufruf.

```bash
python3 -B scripts/init.py
python3 -B scripts/test.py 'images-local/Testbild 1.jpg'
```

Der Durchstich ist bestanden, wenn das Init-Skript die Komponentennamen ausgibt und der Test «Durchstich erfolgreich» meldet. Verknüpft im Protokoll den Aufruf, den ausgegebenen S3-Schlüssel und den gleichen Schlüssel im CloudWatch-Eintrag `DURCHSTICH`. Haltet Testperson, Region, Datum mit Zeitzone und `git rev-parse HEAD` fest. Der echte Lab-Nachweis ist offen.

## Berechtigungen und Fehlersuche

- Das Lab-Profil braucht Zugriff auf CloudFormation und die Installation der Ressourcen, `iam:PassRole` für die bestehende Rolle, Schreibzugriff in den In-Bucket und `logs:FilterLogEvents` für den Durchstich. Die Rolle muss Lambda vertrauen und CloudWatch-Logs schreiben dürfen.
- S3 erhält über die Lambda-Ressourcenrichtlinie nur für den vorgesehenen In-Bucket und das Quellkonto die Aufrufberechtigung.
- Bei `ExpiredToken` die Lab-Zugangsdaten erneuern. Bei einem Stackfehler die im Skript ausgegebenen CloudFormation-Ereignisse prüfen. Bei einem ausbleibenden Logeintrag den S3-Trigger, den Quell-Bucket, die Lambda-Richtlinie und CloudWatch-Logs abgleichen.

## Quellen und Projektschritte

- [AWS Lambda – S3-Ereignisse](https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html) und [S3-Ereignisstruktur](https://docs.aws.amazon.com/AmazonS3/latest/userguide/notification-content-structure.html) erklären Aufrufberechtigung und Schlüsselcodierung.
- [CloudFormation – Lambda-Code und Paketierung](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-properties-lambda-function-code.html) und [CloudWatch Logs – FilterLogEvents](https://docs.aws.amazon.com/cli/latest/reference/logs/filter-log-events.html) erklären Deployment und Logabfrage.
- [KI-Nutzung für den technischen Startstand](docs/ki-nutzung.md)

Nach dem Lab-Durchstich folgen die Erkennung und vollständige JSON-Ausgabe, der End-to-End-Test und die Korrekturen aus den realen Testläufen. Die zuständigen Teammitglieder dokumentieren und committen ihre geprüften Beiträge unter ihren eigenen Konten.
