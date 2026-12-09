// Leere Lambda-Funktion für B2. Codex, 09.12.2026.
// Protokolliert den S3-Aufruf. Quelle zum Ereignisformat in README.md.
'use strict';

exports.handler = async (event) => {
  for (const record of event.Records ?? []) {
    const { bucket, object } = record.s3;
    const key = decodeURIComponent(object.key.replace(/\+/g, ' '));
    console.info('DURCHSTICH ' + JSON.stringify({ bucket: bucket.name, key }));
  }
};
