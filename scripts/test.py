"""Prüft den S3-Trigger gegen den CloudWatch-Eintrag des Durchstichs.

Erstellt mit Codex am 09.12.2026. AWS-Quellen und Herkunft siehe README.md.
"""

import argparse
import json
from pathlib import Path
import time
from uuid import uuid4

from common import Aws, AwsError, DEFAULT_CONFIG, ProjectError, STACK_READY, load_config, outputs, run_main


def image_type(path):
    if not path.is_file():
        raise ProjectError(f'Bilddatei fehlt: {path}')
    with path.open('rb') as image:
        marker = image.read(8)
    if marker == b'\x89PNG\r\n\x1a\n':
        return 'image/png'
    if marker.startswith(b'\xff\xd8\xff'):
        return 'image/jpeg'
    raise ProjectError('Die Datei beginnt weder mit einer PNG- noch mit einer JPEG-Signatur.')


def wait_for_invocation(aws, log_group, bucket, key, timeout):
    deadline = time.monotonic() + timeout
    start = str(int((time.time() - 60) * 1000))
    while (remaining := deadline - time.monotonic()) > 0:
        try:
            response = aws.run('logs', 'filter-log-events', '--log-group-name', log_group,
                               '--start-time', start, '--filter-pattern', 'DURCHSTICH', timeout=remaining)
        except AwsError as error:
            # Die Loggruppe kann bis zum ersten Lambda-Aufruf fehlen.
            if error.code != 'ResourceNotFoundException':
                raise
        else:
            for event in response['events']:
                _, found, body = event['message'].partition('DURCHSTICH ')
                if found and json.loads(body) == {'bucket': bucket, 'key': key}:
                    return
        time.sleep(max(0, min(3, deadline - time.monotonic())))
    raise ProjectError(f'Kein passender Lambda-Aufruf innert {timeout} Sekunden in {log_group}.')


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('image', type=Path)
    parser.add_argument('--config', type=Path, default=DEFAULT_CONFIG)
    parser.add_argument('--timeout', type=int, default=180, help='Wartezeit auf den CloudWatch-Logeintrag')
    args = parser.parse_args()
    if args.timeout < 1:
        raise ProjectError('--timeout braucht einen positiven Sekundenwert.')

    content_type = image_type(args.image)
    config = load_config(args.config)
    aws = Aws(config['region'])
    account = aws.identity(config)
    stack = aws.stack(config['stack_name'])
    names = outputs(stack)
    if (stack['StackStatus'] not in STACK_READY or names.get('Mode') != 'smoke' or
            names.get('InBucketName') != config['in_bucket'] or names.get('FunctionName') != config['function_name']):
        raise ProjectError('Stack passt nicht zur Durchstich-Konfiguration. Init und Stack-Status prüfen.')

    run_id = uuid4().hex
    bucket = names['InBucketName']
    key = f'uploads/{run_id}/{args.image.name}'
    if len(key.encode('utf-8')) > 1024:
        raise ProjectError('Der S3-Schlüssel ist länger als 1024 Bytes. Verwendet einen kürzeren Dateinamen.')

    print(f'Lauf-ID: {run_id}\nEingabe: s3://{bucket}/{key}', flush=True)
    aws.run('s3api', 'put-object', '--bucket', bucket, '--key', key,
            '--expected-bucket-owner', account, '--if-none-match', '*',
            '--content-type', content_type, '--body', str(args.image.resolve()))
    log_group = f"/aws/lambda/{config['function_name']}"
    wait_for_invocation(aws, log_group, bucket, key, args.timeout)
    print(f'Durchstich erfolgreich. Passender Lambda-Aufruf in {log_group}.')


if __name__ == '__main__':
    run_main(main)
