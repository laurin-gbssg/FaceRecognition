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

## Gleiche Ergebnisse in CloudWatch, JSON und Testkonsole

Die folgenden CloudWatch-Einträge stammen aus dem Learner Lab vom 9. Dezember 2026. Eingabe- und Ergebnisschlüssel stimmen je Zeile mit dem verlinkten Testlauf überein. Namen und `MatchConfidence` stimmen mit dessen Testausgabe und der heruntergeladenen JSON-Datei überein.

| Testlauf und Eingabe-ID | CloudWatch-Zeit (UTC) | Inhalt der Meldung |
|---|---|---|
| [E2E-02](lab-aufzeichnungen.md#e2e-02) · `1ebc1d0b4436481db2447c18432a14b3` | `08:49:08.734` | Analyse erfolgreich, keine bekannten Persönlichkeiten erkannt. `matches` ist leer. [JSON](e2e-02.json) |
| [E2E-05](lab-aufzeichnungen.md#e2e-05) · `9ffd098f49b2409a80046acb85b42c4c` | `08:49:56.136` | Jeff Bezos `99.99857330322266 %`, Laura Sánchez `99.8359375 %`. [JSON](e2e-05.json) |
| [E2E-06](lab-aufzeichnungen.md#e2e-06) · `df1dc82314c44e2f9417814ac59fd044` | `08:53:11.996` | Jeff Bezos `99.99990844726562 %`. [JSON](e2e-06.json) |

Im Mehrpersonenlauf E2E-05 enthält das Ergebnis zusätzlich zu den zwei Treffern ein nicht zugeordnetes Gesicht in `UnrecognizedFaces`. [Vollständige Analyseantwort aus E2E-05](e2e-05.json)
