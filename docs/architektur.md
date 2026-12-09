# Architektur und Berechtigungen

![Datenfluss vom Linux-Client über zwei S3-Buckets und Lambda zu Rekognition und zurück zum Linux-Client](diagramme/datenfluss.svg)

Jeder Upload in den In-Bucket löst die Funktion aus. Das Testskript verwendet `uploads/` zur Ablage seiner Testbilder. Lambda liest das Foto über eine S3-Referenz in der Rekognition-Anfrage und schreibt das Ergebnis unter `results/` in den Out-Bucket. Der Client verbindet Ausgabe und Upload über den berechneten Schlüssel. Der Out-Bucket hat keine Ereignisbenachrichtigung und seine Ergebnisobjekte lösen keine Analyse aus.

## Warum diese Umsetzung

| Entscheidung im Entwurf | Wirkung auf Betrieb und Abnahme |
|---|---|
| CloudFormation mit vorhandener Ausführungsrolle | Das Init-Skript setzt `lambda/durchstich.js` oder `lambda/index.js` in die versionierte Vorlage ein. CloudFormation paketiert den Code jeweils als ZIP mit `index.handler`. Kein zusätzlicher Artefakt-Bucket ist nötig. Wiederholung, Fehlerstatus und Ressourcenstand lassen sich am selben Stack prüfen. Die nötigen CloudFormation-Rechte sind im Lab zu bestätigen. |
| Aufrufberechtigung vor dem Trigger | Die Ressourcenrichtlinie wird aus Bucketname und Konto aufgebaut. Der In-Bucket wartet auf diese Freigabe. Dadurch kann S3 das Ziel bei der Trigger-Konfiguration validieren, ohne eine zirkuläre Abhängigkeit im Stack zu erzeugen. |
| Private Buckets mit S3 Block Public Access, `BucketOwnerEnforced` und SSE-S3 | Die Testperson braucht eine autorisierte AWS-Identität für Upload und Ergebnis. CloudFormation verwaltet diese Einstellungen für beide Buckets. |
| Rekognition mit S3-Referenz | Foto und Regionalendpunkt liegen in derselben AWS-Region. Das JSON enthält alle fachlichen SDK-Felder samt `CelebrityFaces`, `UnrecognizedFaces` und weiteren gelieferten Feldern. `$metadata` enthält Transportinformationen und wird weggelassen. |
| Eindeutiger Upload-Schlüssel und bedingter S3-Schreibzugriff | Für `uploads/<Lauf-ID>/<Dateiname>` entsteht `results/<SHA-256 des UTF-8-Upload-Schlüssels>.json`. Schreibschutz über `IfNoneMatch: '*'` schützt das erste Ergebnis bei erneuter Zustellung. Eine zweite Analyse kann bei einer erneuten Zustellung trotzdem stattfinden. Für neue Fotos und erneute Analysen verwendet auch ein manueller Uploader einen neuen Schlüssel. |
| Fehler je Record und Fehlerstatus für den Batch | Die Funktion dekodiert die von S3 formcodierten Schlüssel und verarbeitet sämtliche Records. Fehler enthalten den betroffenen Schlüssel. Wenn ein Record fehlschlägt, kann Lambda den Batch erneut zustellen. Vorhandene Ergebnisse bleiben erhalten. |

## Wer darf was

| Identität | Benötigter Zugriff | Beleg im Lab |
|---|---|---|
| Linux-Client mit temporärer Lab-Identität | AWS STS, Stack anlegen, beschreiben und aktualisieren, dessen Ereignisse lesen und Projektressourcen bereitstellen. `iam:PassRole` für die Lambda-Rolle. Beim Test `s3:PutObject` auf `uploads/*`, `s3:GetObject` auf `results/*` und `s3:ListBucket` für den Out-Bucket, damit ausstehende Ergebnisse als `NoSuchKey` erkennbar sind. `logs:FilterLogEvents` für den Durchstich. | [Init-Protokoll](nachweise/backend-init.txt) und [Testprotokoll](tests.md). |
| S3 über Lambda-Ressourcenrichtlinie | `lambda:InvokeFunction` für Principal `s3.amazonaws.com`, eingeschränkt auf den ARN des In-Buckets und das Lambda-Konto. | [Ressourcenrichtlinie und Bucket-Kontrolle](nachweise/ressourcen.md). |
| Lambda-Ausführungsrolle | Vertrauen für `lambda.amazonaws.com`. Zugriff mit `s3:GetObject` auf Objekte im In-Bucket, `rekognition:RecognizeCelebrities` auf `*` und `s3:PutObject` auf `results/*` im Out-Bucket. CloudWatch `logs:CreateLogGroup`, `logs:CreateLogStream` und `logs:PutLogEvents` soweit nötig für die Funktions-Loggruppe. | [LabRole und tatsächlich geprüfte Rechte](nachweise/ressourcen.md). |

CloudFormation nutzt hier die Rechte der deployenden Identität für die Stack-Aktionen. Die konfigurierte Lambda-Rolle wird erst zur Ausführung der Funktion verwendet. Die Tabellenrechte beschreiben den Bedarf. Wenn die vorhandene Lab-Rolle umfassender ist, dokumentiert ihre tatsächlichen Grenzen und welche Kontrollen ihr einsehen konntet.

Im geprüften Lab lief die Funktion mit `nodejs22.x` und der vorhandenen `LabRole`. Bucket-Schutz, S3-Aufruf und Ausführungsrolle wurden direkt aus AWS abgefragt. Die [Ressourcenkontrolle](nachweise/ressourcen.md) enthält die Ergebnisse. Die vorhandene Rolle wurde im Lab übernommen. Ihre tatsächlich wirksamen Analyse- und S3-Rechte sind durch die Läufe belegt.

## Aussage der Konfidenz

`CelebrityFaces[].MatchConfidence` gehört zur Zuordnung einer bekannten Person. `CelebrityFaces[].Face.Confidence` gehört zur Erkennung des Gesichts. Für die Konsolenausgabe werden `Name` und `MatchConfidence` verwendet. Der Test prüft den erwarteten Namen anhand seines Solls im Testprotokoll. Das Skript prüft Struktur und Wertebereich.

Im Lab kam beim Obama-Porträt die Zuordnung zu Rob Nabors trotz einer hohen `MatchConfidence` zurück. Der Dienst bewahrt die fachliche Antwort der API. Das Protokoll vergleicht die Identitätszuordnung anhand der dokumentierten Bildquelle.

## AWS-Primärquellen

- Eingabe, fachliche Antwort und Fehler. [Amazon Rekognition – Recognizing celebrities](https://docs.aws.amazon.com/rekognition/latest/dg/celebrities.html) · [Amazon Rekognition API – RecognizeCelebrities](https://docs.aws.amazon.com/rekognition/latest/APIReference/API_RecognizeCelebrities.html) · [Amazon Rekognition API – S3Object](https://docs.aws.amazon.com/rekognition/latest/APIReference/API_S3Object.html) · [Berechtigungen für RecognizeCelebrities](https://docs.aws.amazon.com/service-authorization/latest/reference/list_amazonrekognition.html)
- Ereignisformat, Mehrfachzustellung und Aufrufberechtigung. [Amazon S3 – Event message structure](https://docs.aws.amazon.com/AmazonS3/latest/userguide/notification-content-structure.html) · [Amazon S3 – Event Notifications](https://docs.aws.amazon.com/AmazonS3/latest/userguide/EventNotifications.html) · [AWS Lambda – S3-Ereignisse](https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html)
- Bedingtes Schreiben und Lesen von Objekten. [Amazon S3 – Conditional writes](https://docs.aws.amazon.com/AmazonS3/latest/userguide/conditional-writes.html) · [Amazon S3 API – GetObject](https://docs.aws.amazon.com/AmazonS3/latest/API/API_GetObject.html) · [Amazon S3 – Bucket naming rules](https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucketnamingrules.html)
- Paketierung, Trigger-Abhängigkeit und Wiederaufnahme. [AWS Lambda – Node.js](https://docs.aws.amazon.com/lambda/latest/dg/lambda-nodejs.html) · [AWS CloudFormation – Lambda Code](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-properties-lambda-function-code.html) · [AWS CloudFormation – NotificationConfiguration](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-properties-s3-bucket-notificationconfiguration.html) · [AWS CloudFormation – Stack failure options](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/stack-failure-options.html)
- Nachweis des Durchstichs über die Funktions-Loggruppe. [CloudWatch Logs – filter-log-events](https://docs.aws.amazon.com/cli/latest/reference/logs/filter-log-events.html)
