// FaceRecognition – Lambda-Funktion: analysiert Fotos aus dem In-Bucket mit Rekognition
// und speichert das Ergebnis als JSON im Out-Bucket.
// Autoren: Laurin Polla, Nicolas Rickenbach · Datum: 09.12.2026, geändert 16.12.2026
// Erstellt mit Codex, mit Claude gekürzt und kommentiert (siehe docs/ki-nutzung.md).
// Quellen:
//   https://docs.aws.amazon.com/rekognition/latest/dg/celebrities.html
//   https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html
//   https://docs.aws.amazon.com/AmazonS3/latest/userguide/notification-content-structure.html
'use strict';

const { createHash } = require('node:crypto');
const { S3Client, PutObjectCommand } = require('@aws-sdk/client-s3');
const { RekognitionClient, RecognizeCelebritiesCommand } = require('@aws-sdk/client-rekognition');

// Die AWS-Clients nutzen automatisch Region und Rechte der Lambda-Rolle (LabRole).
const s3 = new S3Client({});
const rekognition = new RekognitionClient({});

// Wird von S3 bei jedem Upload in den In-Bucket aufgerufen.
exports.handler = async (event) => {
  // Ein Ereignis kann mehrere Uploads enthalten. Ohne Records (z. B. Testaufruf) passiert nichts.
  for (const record of event.Records ?? []) {
    const bucket = record.s3.bucket.name;
    // S3 liefert den Schlüssel URL-kodiert (Leerzeichen als "+").
    const key = decodeURIComponent(record.s3.object.key.replace(/\+/g, ' '));
    await analyse(bucket, key);
  }
};

async function analyse(bucket, key) {
  // Rekognition liest das Bild direkt aus S3 und sucht bekannte Persönlichkeiten.
  // $metadata (technische Antwortdaten des SDK) wird abgetrennt und nicht gespeichert.
  const { $metadata, ...result } = await rekognition.send(new RecognizeCelebritiesCommand({
    Image: { S3Object: { Bucket: bucket, Name: key } },
  }));
  // Leere Listen immer ausschreiben, damit das Testskript auch "keine Treffer" erkennt.
  result.CelebrityFaces ??= [];
  result.UnrecognizedFaces ??= [];

  // Ergebnisname = SHA-256 des Upload-Schlüssels. test.sh berechnet denselben Namen.
  const resultKey = `results/${createHash('sha256').update(key).digest('hex')}.json`;
  await s3.send(new PutObjectCommand({
    Bucket: process.env.OUT_BUCKET,
    Key: resultKey,
    Body: JSON.stringify(result, null, 2),
    ContentType: 'application/json',
  }));

  // Namen und MatchConfidence im CloudWatch-Log ausgeben.
  const matches = result.CelebrityFaces.map(({ Name, MatchConfidence }) => ({ Name, MatchConfidence }));
  console.info(JSON.stringify({ key, resultKey, matches }));
}
