# Architektur

## Datenfluss

```mermaid
sequenceDiagram
  participant T as test.sh
  participant I as In-Bucket
  participant L as Lambda
  participant R as Rekognition
  participant O as Out-Bucket
  T->>I: Foto mit neuer Lauf-ID
  I->>L: s3:ObjectCreated
  L->>R: RecognizeCelebrities
  R-->>L: Gesichter
  L->>O: results/Hash.json
  T->>O: wartet und lädt JSON
```

Beide Buckets sind privat, nur der In-Bucket hat einen Trigger. Der Hash (SHA-256 des Upload-Schlüssels) wird von Lambda und Test gleich berechnet. Ein doppeltes S3-Ereignis überschreibt dieselbe Datei. `MatchConfidence` bewertet die Zuordnung zu einer Person, `Face.Confidence` die Gesichtserkennung.

[S3-Ereignisstruktur](https://docs.aws.amazon.com/AmazonS3/latest/userguide/notification-content-structure.html) · [Rekognition-API](https://docs.aws.amazon.com/rekognition/latest/APIReference/API_RecognizeCelebrities.html)

## Berechtigungen

```mermaid
flowchart LR
  C[Linux-CLI mit Lab-Identität] -->|installieren, hochladen, herunterladen| A[AWS-Stack]
  S[S3 In-Bucket] -->|lambda:InvokeFunction| L[Lambda]
  L -->|LabRole| Z[Bild lesen, Rekognition, JSON schreiben, Logs]
```

Die Aufrufberechtigung gilt nur für den In-Bucket und das Lab-Konto. Die CLI braucht `iam:PassRole`, für die Erstkonfiguration `iam:GetRole` und `s3:ListBucket` am Out-Bucket. [Ressourcenkontrolle](nachweise/ressourcen.md)

[AWS Lambda – S3-Ereignisse](https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html) · [CloudFormation – Benachrichtigungen](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-properties-s3-bucket-notificationconfiguration.html)

## Installation

```mermaid
flowchart TD
  A[init.sh] --> B[Konfiguration und LabRole lesen] --> C[Code in stack.json einsetzen] --> D[CloudFormation] --> E[Buckets, Lambda, Berechtigung]
```

Ein zweiter Aufruf prüft oder aktualisiert denselben Stack. Bei Fehlern bleiben erstellte Ressourcen erhalten (`--disable-rollback`). Inline-Code ist auf 4 MB begrenzt, die direkt übergebene Vorlage auf 51 200 Bytes.

[Inline-Code](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-properties-lambda-function-code.html) · [Vorlagengrösse](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/cloudformation-limits.html) · [Stack-Fehleroptionen](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/stack-failure-options.html) · [AWS CLI – IAM-Rolle lesen](https://docs.aws.amazon.com/cli/latest/reference/iam/get-role.html)

## Einzelprüfung am 6. Januar

Übt am [ersten eigenen Lab-Lauf](tests.md#team-01--einzelporträt-jeff-bezos) und erklärt jede Stelle in eigenen Worten.

| Datei | Kernpunkt |
|---|---|
| `scripts/init.sh`, `infra/stack.json` | Liest `LabRole`, leitet stabile Namen ab, erstellt den Stack. |
| `scripts/common.sh` | Gemeinsame Konfigurationsprüfung und AWS-CLI-Aufrufe. |
| `lambda/index.js` | Dekodiert den S3-Schlüssel, ruft Rekognition auf, schreibt JSON. |
| `scripts/test.sh` | Neue Lauf-ID, Upload, Warten auf den Ergebnis-Hash, Ausgabe. |

Zwei beobachtete Fehler: `InvalidClientTokenId` ist ein Anmeldefehler vor dem Upload. Beim Obama-Foto kam eine gültige Antwort mit falscher Person, ein hoher Wert belegt also keine Identität.
