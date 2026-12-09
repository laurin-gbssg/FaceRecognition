// FaceRecognition – erstellt mit Codex am 09.12.2026.
// Menschliche Prüfung und tatsächliche Projektbeiträge siehe docs/ki-nutzung.md.
// AWS-Quellen und Annahmen zur Ausführungsrolle siehe docs/architektur.md.
'use strict';

const { createHash } = require('node:crypto');
const { S3Client, PutObjectCommand } = require('@aws-sdk/client-s3');
const { RekognitionClient, RecognizeCelebritiesCommand } = require('@aws-sdk/client-rekognition');

const s3 = new S3Client({});
const rekognition = new RekognitionClient({});

// Verarbeitet die Records einer S3-Benachrichtigung. Ein Fehler wird pro Upload
// protokolliert. Fehlerhafte Batches bleiben für Lambda als Fehler erkennbar.
exports.handler = async (event) => {
  if (event?.Event === 's3:TestEvent') return;
  if (!Array.isArray(event?.Records) || event.Records.length === 0) {
    throw new Error('S3-Ereignis ohne Records');
  }

  const failures = [];
  for (const record of event.Records) {
    const bucket = record?.s3?.bucket?.name;
    const encodedKey = record?.s3?.object?.key;
    let key = encodedKey;
    try {
      key = decodeURIComponent(encodedKey?.replace(/\+/g, ' ') ?? '');
      if (record?.eventSource !== 'aws:s3' || !record?.eventName?.startsWith('ObjectCreated:') ||
          bucket !== process.env.IN_BUCKET || !key) {
        throw new Error('Unerwartete S3-Ereignisquelle oder unerwarteter Objektschlüssel');
      }
      await processUpload(bucket, key);
    } catch (error) {
      console.error(JSON.stringify({ bucket, key, error: error.name, message: error.message }));
      failures.push(error);
    }
  }
  if (failures.length) throw new AggregateError(failures, `${failures.length} Upload(s) fehlgeschlagen`);
};

async function processUpload(bucket, key) {
  // Upload-Schlüssel werden nie wiederverwendet. Funktion und Test berechnen
  // denselben kurzen Ergebnisschlüssel auch für lange oder nicht-ASCII S3-Keys.
  const resultKey = `results/${createHash('sha256').update(key).digest('hex')}.json`;
  const outBucket = process.env.OUT_BUCKET;
  if (!outBucket) {
    throw new Error('Unerwartete Lambda-Konfiguration');
  }

  // Die Ausführungsrolle braucht Lesezugriff auf das S3-Objekt. Rekognition
  // erhält eine S3-Referenz aus derselben Region und liest das Objekt darüber.
  const response = await rekognition.send(new RecognizeCelebritiesCommand({
    Image: { S3Object: { Bucket: bucket, Name: key } },
  }));
  // Nur die Transportmetadaten des SDK entfallen. Leere Listen sind
  // auch dann explizit, wenn das SDK sie in der Antwort auslässt.
  const { $metadata, ...analysis } = response;
  const result = {
    ...analysis,
    CelebrityFaces: analysis.CelebrityFaces ?? [],
    UnrecognizedFaces: analysis.UnrecognizedFaces ?? [],
  };

  const matches = result.CelebrityFaces.map(({ Name, MatchConfidence }) => ({ Name, MatchConfidence }));
  try {
    // Atomare Bedingung hält das erste Ergebnis auch bei paralleler Zustellung.
    // Ein anderer Schreibfehler muss bis zum Handler weitergegeben werden.
    await s3.send(new PutObjectCommand({
      Bucket: outBucket,
      Key: resultKey,
      Body: JSON.stringify(result, null, 2) + '\n',
      ContentType: 'application/json',
      IfNoneMatch: '*',
    }));
  } catch (error) {
    if (error.$metadata?.httpStatusCode !== 412) throw error;
    console.info(JSON.stringify({ bucket, key, resultKey, message: 'Ergebnis bereits vorhanden' }));
    return;
  }

  const message = matches.length ? 'Erkannte Persönlichkeiten' :
    'Analyse erfolgreich, keine bekannten Persönlichkeiten erkannt';
  console.info(JSON.stringify({ bucket, key, resultKey, message, matches }));
}
