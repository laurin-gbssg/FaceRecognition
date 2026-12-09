# Lab-Aufzeichnungen

CLI-Ausgaben der Codex-Läufe am 9. Dezember 2026 im AWS Academy Learner Lab. Das lokale Pfadpräfix und Kontonummern wurden ersetzt. Die Befehle, Lauf-IDs, Ausgaben und Exitcodes stammen aus den tatsächlichen Läufen. Die ausgewählten JSON-Belege liegen im selben Ordner.

## Vorprüfung

```text
Zeit: 2026-12-09T09:46:43+01:00 (Europe/Zurich)
Commit: e6b92a953a5fb43f8bfad3c34890b558fb76b0b0
Region: us-east-1
$ python3 -B $PROJEKTUMGEBUNG/work/../outputs/FaceRecognition/scripts/test.py --config $PROJEKTUMGEBUNG/work/learner-lab.K0fB69IQ/project.local.json --timeout 90 --output-dir $PROJEKTUMGEBUNG/work/lab-analysis/backend-image-results $PROJEKTUMGEBUNG/work/lab-analysis/images/Porträt\ Test.jpg
Lauf-ID: 1366a4cd0f8a4a048b1710cbe8497665
Eingabe: s3://gbs-fr-smoke-2db6366529-in/uploads/1366a4cd0f8a4a048b1710cbe8497665/Porträt Test.jpg
Erwartetes Ergebnis: s3://gbs-fr-smoke-2db6366529-out/results/e70e45aeb91e848ac7625ee9e90e8b195eb5c93408f8759ff7c5e13f66a1ba4b.json
Rob Nabors – MatchConfidence: 99.99987030029297%
JSON-Datei: $PROJEKTUMGEBUNG/work/lab-analysis/backend-image-results/1366a4cd0f8a4a048b1710cbe8497665.json
Exitcode: 0
```

## E2E-01

```text
Zeit: 2026-12-09T09:48:47+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/test.py --config $PROJEKTUMGEBUNG/work/learner-lab.K0fB69IQ/project.local.json --timeout 90 --output-dir $PROJEKTUMGEBUNG/work/lab-analysis/e2e-01-results $PROJEKTUMGEBUNG/work/lab-analysis/images/Porträt\ Test.jpg
Lauf-ID: 0df2558973ab4faa905dd2884fdd0bb8
Eingabe: s3://gbs-fr-smoke-2db6366529-in/uploads/0df2558973ab4faa905dd2884fdd0bb8/Porträt Test.jpg
Erwartetes Ergebnis: s3://gbs-fr-smoke-2db6366529-out/results/d1fb7140b41c159a11a4dfafe636bcbc38001cfdf0b57ab428f8c371b92997f9.json
Rob Nabors – MatchConfidence: 99.99987030029297%
JSON-Datei: $PROJEKTUMGEBUNG/work/lab-analysis/e2e-01-results/0df2558973ab4faa905dd2884fdd0bb8.json
Exitcode: 0
```

## E2E-02

```text
Zeit: 2026-12-09T09:49:01+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/test.py --config $PROJEKTUMGEBUNG/work/learner-lab.K0fB69IQ/project.local.json --timeout 90 --output-dir $PROJEKTUMGEBUNG/work/lab-analysis/e2e-02-results $PROJEKTUMGEBUNG/work/lab-analysis/images/Ohne\ Gesichter.png
Lauf-ID: 1ebc1d0b4436481db2447c18432a14b3
Eingabe: s3://gbs-fr-smoke-2db6366529-in/uploads/1ebc1d0b4436481db2447c18432a14b3/Ohne Gesichter.png
Erwartetes Ergebnis: s3://gbs-fr-smoke-2db6366529-out/results/d2885316de841145adec4fbd89cad03f21fe2e8793cfb9c49b2e1d76d97ada9c.json
Analyse erfolgreich. Keine bekannten Persönlichkeiten erkannt.
JSON-Datei: $PROJEKTUMGEBUNG/work/lab-analysis/e2e-02-results/1ebc1d0b4436481db2447c18432a14b3.json
Exitcode: 0
```

## E2E-03

```text
Zeit: 2026-12-09T09:49:10+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/test.py --config $PROJEKTUMGEBUNG/work/learner-lab.K0fB69IQ/project.local.json --timeout 90 --output-dir $PROJEKTUMGEBUNG/work/lab-analysis/e2e-03-results $PROJEKTUMGEBUNG/work/lab-analysis/images/Zwei\ Persönlichkeiten.jpg
Lauf-ID: 5cd3410c9dfd4d438e2a2de3cd4e9680
Eingabe: s3://gbs-fr-smoke-2db6366529-in/uploads/5cd3410c9dfd4d438e2a2de3cd4e9680/Zwei Persönlichkeiten.jpg
Erwartetes Ergebnis: s3://gbs-fr-smoke-2db6366529-out/results/b593b27b01d2d19a3bb9d867c88a0e0c35900b8ce2f9f7f8dcebe67b3d3736e6.json
Rob Nabors – MatchConfidence: 99.9998779296875%
Joe Biden – MatchConfidence: 99.99832153320312%
JSON-Datei: $PROJEKTUMGEBUNG/work/lab-analysis/e2e-03-results/5cd3410c9dfd4d438e2a2de3cd4e9680.json
Exitcode: 0
```

## E2E-01-R

```text
Zeit: 2026-12-09T09:49:23+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/test.py --config $PROJEKTUMGEBUNG/work/learner-lab.K0fB69IQ/project.local.json --timeout 90 --output-dir $PROJEKTUMGEBUNG/work/lab-analysis/e2e-01-repeat-results $PROJEKTUMGEBUNG/work/lab-analysis/images/Porträt\ Test.jpg
Lauf-ID: 861bae128322452d867e106cb0a56c6f
Eingabe: s3://gbs-fr-smoke-2db6366529-in/uploads/861bae128322452d867e106cb0a56c6f/Porträt Test.jpg
Erwartetes Ergebnis: s3://gbs-fr-smoke-2db6366529-out/results/1bedab890898212a2f51e6ad8bcf3b4de128a3b110e5a37a3da36d81dcd39f3d.json
Rob Nabors – MatchConfidence: 99.99987030029297%
JSON-Datei: $PROJEKTUMGEBUNG/work/lab-analysis/e2e-01-repeat-results/861bae128322452d867e106cb0a56c6f.json
Exitcode: 0
```

## E2E-04

```text
Zeit: 2026-12-09T09:49:38+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/test.py --config $PROJEKTUMGEBUNG/work/learner-lab.K0fB69IQ/project.local.json --timeout 90 --output-dir $PROJEKTUMGEBUNG/work/lab-analysis/e2e-04-results $PROJEKTUMGEBUNG/work/lab-analysis/images/Jeff\ Bezos.jpg
Lauf-ID: 5e75402c52d447c7bd1e5ec3393b0cc6
Eingabe: s3://gbs-fr-smoke-2db6366529-in/uploads/5e75402c52d447c7bd1e5ec3393b0cc6/Jeff Bezos.jpg
Erwartetes Ergebnis: s3://gbs-fr-smoke-2db6366529-out/results/222a90bcc9eddc778ab8eab4ba654ed859ce83d4985e7d259056f253d0517c3a.json
Jeff Bezos – MatchConfidence: 99.99127960205078%
Gina Riley – MatchConfidence: 75.48396301269531%
JSON-Datei: $PROJEKTUMGEBUNG/work/lab-analysis/e2e-04-results/5e75402c52d447c7bd1e5ec3393b0cc6.json
Exitcode: 0
```

## E2E-05

```text
Zeit: 2026-12-09T09:49:47+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/test.py --config $PROJEKTUMGEBUNG/work/learner-lab.K0fB69IQ/project.local.json --timeout 90 --output-dir $PROJEKTUMGEBUNG/work/lab-analysis/e2e-05-results $PROJEKTUMGEBUNG/work/lab-analysis/images/Bezos\ und\ Sánchez.jpg
Lauf-ID: 9ffd098f49b2409a80046acb85b42c4c
Eingabe: s3://gbs-fr-smoke-2db6366529-in/uploads/9ffd098f49b2409a80046acb85b42c4c/Bezos und Sánchez.jpg
Erwartetes Ergebnis: s3://gbs-fr-smoke-2db6366529-out/results/ca820f23d3c45447535900dae72477823181a553b0ca4031ce0221b90a5f4750.json
Jeff Bezos – MatchConfidence: 99.99857330322266%
Laura Sánchez – MatchConfidence: 99.8359375%
JSON-Datei: $PROJEKTUMGEBUNG/work/lab-analysis/e2e-05-results/9ffd098f49b2409a80046acb85b42c4c.json
Exitcode: 0
```

## E2E-06

```text
Zeit: 2026-12-09T09:53:02+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/test.py --config $PROJEKTUMGEBUNG/work/lab-analysis/namensprobe.local.json --timeout 90 --output-dir $PROJEKTUMGEBUNG/work/lab-analysis/e2e-06-results $PROJEKTUMGEBUNG/work/lab-analysis/images/Jeff\ Bezos\ Einzelporträt.jpg
Lauf-ID: df1dc82314c44e2f9417814ac59fd044
Eingabe: s3://gbs-fr-name-ebbafc191c-in/uploads/df1dc82314c44e2f9417814ac59fd044/Jeff Bezos Einzelporträt.jpg
Erwartetes Ergebnis: s3://gbs-fr-name-ebbafc191c-out/results/794b739f4de37747df8704172ad993462dd09817c605978ea2b62a45c2d14f75.json
Jeff Bezos – MatchConfidence: 99.99990844726562%
JSON-Datei: $PROJEKTUMGEBUNG/work/lab-analysis/e2e-06-results/df1dc82314c44e2f9417814ac59fd044.json
Exitcode: 0
```

## Init – Stack-Update

```text
Zeit: 2026-12-09T09:46:18+01:00 (Europe/Zurich)
Commit: e6b92a953a5fb43f8bfad3c34890b558fb76b0b0
Region: us-east-1
$ python3 -B scripts/init.py --mode analyse --config $PROJEKTUMGEBUNG/work/learner-lab.K0fB69IQ/project.local.json
AWS-Identität geprüft, Zielregion: us-east-1
Stack-Status: UPDATE_IN_PROGRESS
Stack-Status: UPDATE_COMPLETE
Stack: gbs-fr-smoke-2db6366529 (UPDATE_COMPLETE)
FunctionName: gbs-fr-smoke-2db6366529
Runtime: nodejs22.x
OutBucketName: gbs-fr-smoke-2db6366529-out
Mode: analyse
InBucketName: gbs-fr-smoke-2db6366529-in
Exitcode: 0
```

## Init – Wiederholung

```text
Zeit: 2026-12-09T09:48:40+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/init.py --config $PROJEKTUMGEBUNG/work/learner-lab.K0fB69IQ/project.local.json
AWS-Identität geprüft, Zielregion: us-east-1
Stack entspricht bereits der Konfiguration.
Stack: gbs-fr-smoke-2db6366529 (UPDATE_COMPLETE)
FunctionName: gbs-fr-smoke-2db6366529
Runtime: nodejs22.x
OutBucketName: gbs-fr-smoke-2db6366529-out
Mode: analyse
InBucketName: gbs-fr-smoke-2db6366529-in
Exitcode: 0
```

## Init – Neuanlage mit anderen Namen

```text
Zeit: 2026-12-09T09:51:57+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/init.py --config $PROJEKTUMGEBUNG/work/lab-analysis/namensprobe.local.json
AWS-Identität geprüft, Zielregion: us-east-1
Stack-Status: CREATE_IN_PROGRESS
Stack-Status: CREATE_COMPLETE
Stack: gbs-fr-name-ebbafc191c (CREATE_COMPLETE)
FunctionName: gbs-fr-name-ebbafc191c
Runtime: nodejs22.x
OutBucketName: gbs-fr-name-ebbafc191c-out
Mode: analyse
InBucketName: gbs-fr-name-ebbafc191c-in
Exitcode: 0
```

## Init – Wiederholung mit anderen Namen

```text
Zeit: 2026-12-09T09:52:57+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ python3 -B scripts/init.py --config $PROJEKTUMGEBUNG/work/lab-analysis/namensprobe.local.json
AWS-Identität geprüft, Zielregion: us-east-1
Stack entspricht bereits der Konfiguration.
Stack: gbs-fr-name-ebbafc191c (CREATE_COMPLETE)
FunctionName: gbs-fr-name-ebbafc191c
Runtime: nodejs22.x
OutBucketName: gbs-fr-name-ebbafc191c-out
Mode: analyse
InBucketName: gbs-fr-name-ebbafc191c-in
Exitcode: 0
```

## Direkter Rekognition-Aufruf

```text
Zeit: 2026-12-09T09:55:00+01:00 (Europe/Zurich)
Commit: 30c590743bd5155d4c06ae352972a7864e83b927
Region: us-east-1
$ aws rekognition recognize-celebrities --image \{\"S3Object\":\ \{\"Bucket\":\ \"gbs-fr-smoke-2db6366529-in\"\,\ \"Name\":\ \"uploads/0df2558973ab4faa905dd2884fdd0bb8/Portr\\u00e4t\ Test.jpg\"\}\} --query CelebrityFaces\[\].\{Name:Name\,MatchConfidence:MatchConfidence\} --output json
[
    {
        "Name": "Rob Nabors",
        "MatchConfidence": 99.99987030029297
    }
]
Exitcode: 0
```

## Nachprüfung der gestrafften Fassung

Codex prüfte Commit `625c755` am 9. Dezember 2026 im Learner Lab. Der bestehende Stack `gbs-fr-name-ebbafc191c` wurde aktualisiert. Derselbe Init-Aufruf war erneut erfolgreich. Der Test lieferte den erwarteten einzelnen Treffer und passendes JSON.

```text
Zeit: 2026-12-09T10:20:24+01:00 (Europe/Zurich)
Commit: 625c7550897434c204eddc67455b78f5e7e433f2
Region: us-east-1
$ python3 -B scripts/init.py --config $PROJEKTUMGEBUNG/work/lab-analysis/namensprobe.local.json
AWS-Identität geprüft, Zielregion: us-east-1
Stack-Status: UPDATE_IN_PROGRESS
Stack-Status: UPDATE_COMPLETE
Stack: gbs-fr-name-ebbafc191c (UPDATE_COMPLETE)
FunctionName: gbs-fr-name-ebbafc191c
Runtime: nodejs22.x
OutBucketName: gbs-fr-name-ebbafc191c-out
InBucketName: gbs-fr-name-ebbafc191c-in
Exitcode: 0
```

```text
Zeit: 2026-12-09T10:20:41+01:00 (Europe/Zurich)
Commit: 625c7550897434c204eddc67455b78f5e7e433f2
Region: us-east-1
$ python3 -B scripts/init.py --config $PROJEKTUMGEBUNG/work/lab-analysis/namensprobe.local.json
AWS-Identität geprüft, Zielregion: us-east-1
Stack entspricht bereits der Konfiguration.
Stack: gbs-fr-name-ebbafc191c (UPDATE_COMPLETE)
FunctionName: gbs-fr-name-ebbafc191c
Runtime: nodejs22.x
OutBucketName: gbs-fr-name-ebbafc191c-out
InBucketName: gbs-fr-name-ebbafc191c-in
Exitcode: 0
```

```text
Zeit: 2026-12-09T10:20:47+01:00 (Europe/Zurich)
Commit: 625c7550897434c204eddc67455b78f5e7e433f2
Region: us-east-1
$ python3 -B scripts/test.py --config $PROJEKTUMGEBUNG/work/lab-analysis/namensprobe.local.json --timeout 90 --output-dir $PROJEKTUMGEBUNG/work/lab-analysis/compact-image-results $PROJEKTUMGEBUNG/work/lab-analysis/images/Jeff\ Bezos\ Einzelporträt.jpg
Lauf-ID: 70e1e787566a4e15b0db0df6453a85f2
Eingabe: s3://gbs-fr-name-ebbafc191c-in/uploads/70e1e787566a4e15b0db0df6453a85f2/Jeff Bezos Einzelporträt.jpg
Erwartetes Ergebnis: s3://gbs-fr-name-ebbafc191c-out/results/405793d840d05e6544fb65216504700def227da7756bd36fdabb4486c4fc362b.json
Jeff Bezos – MatchConfidence: 99.99990844726562%
JSON-Datei: $PROJEKTUMGEBUNG/work/lab-analysis/compact-image-results/70e1e787566a4e15b0db0df6453a85f2.json
Exitcode: 0
```
