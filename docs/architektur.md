# Architektur

![Foto vom Linux-Client zum In-Bucket. S3 ruft Lambda auf. Lambda fragt Rekognition ab und schreibt das Ergebnis in den Out-Bucket.](diagramme/datenfluss.svg)

Der private In-Bucket meldet `s3:ObjectCreated:*` an Lambda. Die Funktion verwendet die S3-Referenz des Bildes für `RecognizeCelebrities` und schreibt die Antwort in den privaten Out-Bucket. Der Test lädt das Ergebnis herunter. Der Out-Bucket hat keinen Trigger.

## Schlüssel, Wiederholungen und Fehler

Das Testskript gibt jedem Upload einen neuen S3-Schlüssel. Lambda dekodiert den Schlüssel und verarbeitet alle Records. Lambda und Test wenden SHA-256 auf denselben UTF-8-Schlüssel an. Damit berechnen beide unabhängig denselben kurzen Ergebnisschlüssel `results/<Hash>.json`, auch bei Leerzeichen, Umlauten und langen Schlüsseln. S3 lässt das Ergebnis nur beim ersten erfolgreichen Schreiben zu. Wiederholt zugestellte Ereignisse erzeugen so kein zusätzliches Ergebnis. Für eine neue Analyse verwendet ihr einen neuen Upload-Schlüssel.

Das JSON enthält erkannte und unerkannte Gesichter sowie die übrigen vom SDK gelieferten fachlichen Felder. Lambda protokolliert `Name` und `MatchConfidence`. Dieser Wert beschreibt die Zuordnung zu einer bekannten Person. `Face.Confidence` beschreibt die Gesichtserkennung. Analysefehler bleiben über S3-Schlüssel und Meldung im Lambda-Log nachvollziehbar. [S3-Ereignisstruktur](https://docs.aws.amazon.com/AmazonS3/latest/userguide/notification-content-structure.html) · [Rekognition-API](https://docs.aws.amazon.com/rekognition/latest/APIReference/API_RecognizeCelebrities.html) · [Bedingte S3-Schreibzugriffe](https://docs.aws.amazon.com/AmazonS3/latest/userguide/conditional-writes.html)

## Berechtigungen im Lab

| Wer | Aufgabe und Zugriff |
|---|---|
| Linux-CLI mit Lab-Identität | Stack und Ressourcen bereitstellen, bestehende Rolle per `iam:PassRole` übergeben, ins In-Bucket laden und JSON aus dem Out-Bucket herunterladen. Die automatische Erstkonfiguration liest `LabRole` mit `iam:GetRole`. `s3:ListBucket` am Out-Bucket erlaubt, ein ausstehendes Ergebnis von fehlendem Zugriff zu unterscheiden. CloudWatch-Leserechte dienen der Diagnose. |
| S3 | Die Lambda-Ressourcenrichtlinie erlaubt `lambda:InvokeFunction` für `s3.amazonaws.com`, beschränkt auf den ARN des In-Buckets und das Lab-Konto. |
| Lambda | Die vorhandene `LabRole` liest das Eingangsfoto, ruft `rekognition:RecognizeCelebrities` auf, schreibt in den Out-Bucket und protokolliert in CloudWatch. Die AWS-Academy-Konfiguration bestimmt die übrigen Rechte dieser Rolle. |

Die [Ressourcenkontrolle](nachweise/ressourcen.md) belegt Rolle, Bucket-Schutz und Aufrufrichtlinie. Die Vorlage erstellt die Aufrufberechtigung vor der S3-Benachrichtigung. S3 kann das Lambda-Ziel beim Einrichten des Triggers prüfen. [AWS Lambda – S3-Ereignisse](https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html) · [CloudFormation – Benachrichtigungen](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-properties-s3-bucket-notificationconfiguration.html)

## Installation

Init setzt den JavaScript-Code in die CloudFormation-Vorlage ein. CloudFormation erzeugt daraus das ZIP-Paket. AWS begrenzt das Paket für Inline-Code auf 4 MB und die direkt übergebene Vorlage auf 51 200 Bytes. Init prüft die Vorlagengrösse vor dem AWS-Aufruf. Bei einem Stackfehler zeigen die CloudFormation-Ereignisse die Ursache. Init verwendet `--disable-rollback`, um nach korrigierbaren Fehlern bereits erstellte Ressourcen für eine Fortsetzung zu erhalten. [Inline-Code](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-properties-lambda-function-code.html) · [Vorlagengrösse](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/cloudformation-limits.html) · [Stack-Fehleroptionen](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/stack-failure-options.html)

## Einzelprüfung am 6. Januar

Übt anhand [eures ersten eigenen Lab-Laufs](tests.md#team-01--einzelporträt-jeff-bezos). Jede Person zeigt im Repository, wo die folgenden Schritte umgesetzt sind, und erklärt sie in eigenen Worten.

| Stelle im Projekt | So lässt sie sich erklären |
|---|---|
| `scripts/init.py` und `infra/stack.json` | Beim ersten Start liest Init `LabRole` und speichert daraus abgeleitete, pro Lab-Konto stabile Ressourcennamen in der lokalen Konfiguration. Danach übergibt Init die Einstellungen und die Vorlage an CloudFormation. Der Stack verwaltet beide Buckets, Lambda und die Aufrufberechtigung. Derselbe Aufruf kontrolliert oder aktualisiert denselben Stack. [AWS CLI – IAM-Rolle lesen](https://docs.aws.amazon.com/cli/latest/reference/iam/get-role.html) |
| `scripts/common.py` | Hier stehen die gemeinsamen Konfigurationsprüfungen und AWS-CLI-Aufrufe. Die Lab-Identität am Linux-Client darf installieren, hochladen und herunterladen. |
| `lambda/index.js` | S3 darf Lambda für den In-Bucket aufrufen. Lambda nutzt seine eigene `LabRole`, um das Bild zu lesen, Rekognition aufzurufen und ins Out-Bucket zu schreiben. Sie dekodiert den S3-Schlüssel und verarbeitet alle Records des Ereignisses. |
| `scripts/test.py` und Ergebnis in S3 | Eine Zufalls-ID macht den Upload pro Lauf eindeutig. Der Hash des Upload-Schlüssels ergibt auf beiden Seiten denselben kurzen Ergebnisschlüssel. Das Testskript wartet darauf, prüft das JSON und zeigt die Treffer. Beim erneuten Eintreffen desselben S3-Ereignisses behält S3 die erste gespeicherte Antwort. |

Erklärt auch einen beobachteten Fehler. Bei `InvalidClientTokenId` scheiterte die Anmeldung vor dem Upload. Beim Obama-Lauf kam dagegen eine gültige AWS-Antwort mit einer falschen Zuordnung zurück. `MatchConfidence` ist der Zuordnungswert der API. Ein hoher Wert allein belegt die Identität nicht.
