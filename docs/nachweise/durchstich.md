# FaceRecognition · Lab-Durchstich

| Feld | Nachweis |
|---|---|
| Zweck | Erster technischer Durchstich vom Linux-Client über S3 bis zum automatischen Lambda-Aufruf. |
| Ausführung | Codex auf Wunsch des Projektmitglieds, AWS Academy Learner Lab von Ubuntu in WSL. |
| Ereigniszeit | 09.12.2026, 09:40:59 Uhr (MEZ, UTC+1). |
| Getesteter Commit | [c871f0f](https://github.com/laurin-gbssg/FaceRecognition/commit/c871f0f78e9f7fbcbf964f9b13c0e0d03045a691) |
| Konfiguration | Region `us-east-1`, Runtime `nodejs22.x`, Lambda-Ausführungsrolle `LabRole`. |
| Eingabe | Lokal für den Durchstich erzeugte PNG-Testdatei `Durchstich Testbild.png` mit 80 × 80 Pixeln. |
| Soll | Init legt die Projektressourcen an. Der Foto-Upload erzeugt einen Lambda-Logeintrag mit genau dem vom Test ausgegebenen S3-Schlüssel. |
| Ist | Stack `CREATE_COMPLETE`, Test und separater Logabruf erfolgreich. Bucket und Upload-Schlüssel stimmen im Test und in CloudWatch überein. |
| Ergebnis | Technischer Durchstich bestanden. Der Durchstichmodus protokolliert den Aufruf. Die Bildanalyse und ihre End-to-End-Tests folgen in der nächsten Etappe. |

## Ausgeführte Skripte

Die Pfade unten sind relativ zum verwendeten Checkout. Die lokale Konfiguration enthält die Namen und den Rollen-ARN, die Zugangsdaten kamen aus der Lab-Sitzung im Prozess.

```bash
python3 -B scripts/init.py --config ../learner-lab.K0fB69IQ/project.local.json
python3 -B scripts/test.py --config ../learner-lab.K0fB69IQ/project.local.json '../learner-lab.K0fB69IQ/Durchstich Testbild.png'
```

## Tatsächliche Ausgabe

```text
AWS-Identität geprüft, Zielregion: us-east-1
Stack-Status: CREATE_IN_PROGRESS
Stack-Status: CREATE_COMPLETE
Stack: gbs-fr-smoke-2db6366529 (CREATE_COMPLETE)
FunctionName: gbs-fr-smoke-2db6366529
Runtime: nodejs22.x
OutBucketName: gbs-fr-smoke-2db6366529-out
Mode: smoke
InBucketName: gbs-fr-smoke-2db6366529-in
Lauf-ID: 0e1fa2ae554247d183c56cd8365e3477
Eingabe: s3://gbs-fr-smoke-2db6366529-in/uploads/0e1fa2ae554247d183c56cd8365e3477/Durchstich Testbild.png
Durchstich erfolgreich. Passender Lambda-Aufruf in /aws/lambda/gbs-fr-smoke-2db6366529.
2026-12-09T08:40:59.649Z	04195b76-4d81-4ac9-a231-6948a9b1957a	INFO	DURCHSTICH {"bucket":"gbs-fr-smoke-2db6366529-in","key":"uploads/0e1fa2ae554247d183c56cd8365e3477/Durchstich Testbild.png"}
```
