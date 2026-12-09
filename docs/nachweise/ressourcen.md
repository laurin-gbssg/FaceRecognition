# Ressourcenkontrolle im Analysemodus

Abfrage vom 9. Dezember 2026 im Learner Lab `us-east-1`, durchgeführt durch Codex mit AWS CLI. Kontonummern sind für die Dokumentation ersetzt.

| Abfrage | Ergebnis |
|---|---|
| `get-public-access-block` für beide Buckets | Alle vier Schutzoptionen bei beiden Buckets aktiv. |
| `get-bucket-notification-configuration` für den In-Bucket | Eine Lambda-Benachrichtigung mit `s3:ObjectCreated:*`. |
| `get-bucket-notification-configuration` für den Out-Bucket | Erfolgreiche Abfrage mit leerer AWS-CLI-Ausgabe. Kein Handler konfiguriert. |
| `get-function-configuration` | Lambda `Active`, `nodejs22.x`, Ausführungsrolle `LabRole`. |
| `get-policy` der Funktion | `lambda:InvokeFunction` für `s3.amazonaws.com`, eingeschränkt auf ARN des In-Buckets und Quellkonto. |

Die erfolgreiche fachliche Analyse belegt, dass die vorhandene Ausführungsrolle das Eingangsfoto lesen, `RecognizeCelebrities` verwenden, im Out-Bucket schreiben und CloudWatch-Logs ausgeben konnte. Die IAM-Abfragen zeigten drei `VocLabPolicy`-Richtlinien und vier verwaltete AWS-Richtlinien für SSM, EKS und ECR. Die Abfrage der Inline-Richtlinien ergab eine leere Liste. Die Ausführungsrolle wird durch AWS Academy bereitgestellt. Die projektbezogene Aufrufberechtigung enthält die separat geprüften Bedingungen für S3.
