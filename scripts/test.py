"""Lädt ein Bild hoch und prüft die genau diesem S3-Upload zugehörige Antwort.

Erstellt mit Codex am 09.12.2026. Quellen und Projektbeiträge siehe docs/.
"""

import argparse
from hashlib import sha256
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import time
from uuid import uuid4

from common import (
    Aws, AwsError, DEFAULT_CONFIG, ProjectError, ROOT, STACK_READY,
    diagnostic_command, load_config, outputs, run_main,
)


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


def wait_for_result(aws, account, bucket, key, path, timeout):
    deadline = time.monotonic() + timeout
    while (remaining := deadline - time.monotonic()) > 0:
        try:
            aws.run('s3api', 'get-object', '--bucket', bucket, '--key', key,
                    '--expected-bucket-owner', account, str(path), timeout=remaining)
            return
        except AwsError as error:
            if error.code != 'NoSuchKey':
                raise
        time.sleep(max(0, min(3, deadline - time.monotonic())))
    raise ProjectError(f'Kein Ergebnis innert {timeout} Sekunden: s3://{bucket}/{key}')


def wait_for_invocation(aws, log_group, bucket, key, timeout):
    deadline = time.monotonic() + timeout
    start = str(int((time.time() - 60) * 1000))
    marker = 'DURCHSTICH '
    while (remaining := deadline - time.monotonic()) > 0:
        try:
            response = aws.run('logs', 'filter-log-events', '--log-group-name', log_group,
                               '--start-time', start, '--filter-pattern', 'DURCHSTICH', timeout=remaining)
        except AwsError as error:
            # Vor dem ersten Lambda-Aufruf kann die Loggruppe noch fehlen.
            if error.code != 'ResourceNotFoundException':
                raise
        else:
            for event in response['events']:
                _, found, body = event['message'].partition(marker)
                if found and json.loads(body) == {'bucket': bucket, 'key': key}:
                    return
        time.sleep(max(0, min(3, deadline - time.monotonic())))
    raise ProjectError(f'Kein passender Lambda-Aufruf innert {timeout} Sekunden in {log_group}.')


def invalid_constant(value):
    raise ProjectError(f'Ungültiges JSON-Literal: {value}')


def validate_result(path):
    with path.open(encoding='utf-8') as handle:
        result = json.load(handle, parse_constant=invalid_constant)
    if (not isinstance(result, dict) or not isinstance(result.get('CelebrityFaces'), list) or
            not isinstance(result.get('UnrecognizedFaces'), list)):
        raise ProjectError('Das JSON enthält keine gültigen Ergebnislisten von RecognizeCelebrities.')
    for face in result['UnrecognizedFaces']:
        if not isinstance(face, dict):
            raise ProjectError('Ungültiger Eintrag in UnrecognizedFaces.')
    matches = []
    for celebrity in result['CelebrityFaces']:
        if not isinstance(celebrity, dict):
            raise ProjectError('Ungültiger Eintrag in CelebrityFaces.')
        name, confidence = celebrity.get('Name'), celebrity.get('MatchConfidence')
        if not isinstance(name, str) or not name.strip() or type(confidence) not in (int, float) or not 0 <= confidence <= 100:
            raise ProjectError('Ungültiger Name oder MatchConfidence in CelebrityFaces.')
        matches.append((name, confidence))
    return matches


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('image', type=Path)
    parser.add_argument('--config', type=Path, default=DEFAULT_CONFIG)
    parser.add_argument('--mode', choices=('smoke', 'analyse'), default='analyse')
    parser.add_argument('--timeout', type=int, default=180, help='Wartezeit auf die JSON-Datei in Sekunden')
    parser.add_argument('--output-dir', type=Path, default=ROOT / 'results')
    args = parser.parse_args()
    if args.timeout < 1:
        raise ProjectError('--timeout braucht einen positiven Sekundenwert.')

    content_type = image_type(args.image)
    config = load_config(args.config)
    aws = Aws(config['region'])
    account = aws.identity(config)
    in_bucket, out_bucket = config['in_bucket'], config['out_bucket']
    stack = aws.stack(config['stack_name'])
    expected = {'InBucketName': in_bucket, 'OutBucketName': out_bucket,
                'FunctionName': config['function_name'], 'Runtime': config['runtime'], 'Mode': args.mode}
    stack_role = next((item['ParameterValue'] for item in stack['Parameters']
                       if item['ParameterKey'] == 'LambdaRoleArn'), None)
    if (stack['StackStatus'] not in STACK_READY or outputs(stack) != expected or
            stack_role != config['lambda_role_arn']):
        raise ProjectError('Stack passt nicht zur Konfiguration oder zum Modus. Init und Stack-Status prüfen.')

    run_id = uuid4().hex
    input_key = f'uploads/{run_id}/{args.image.name}'
    if len(input_key.encode('utf-8')) > 1024:
        raise ProjectError('Der S3-Schlüssel ist länger als 1024 Bytes. Verwendet einen kürzeren Dateinamen.')
    result_key = f'results/{sha256(input_key.encode("utf-8")).hexdigest()}.json'
    print(f'Lauf-ID: {run_id}\nEingabe: s3://{in_bucket}/{input_key}', flush=True)
    if args.mode == 'analyse':
        args.output_dir.mkdir(parents=True, exist_ok=True)
        print(f'Erwartetes Ergebnis: s3://{out_bucket}/{result_key}', flush=True)
    aws.run('s3api', 'put-object', '--bucket', in_bucket, '--key', input_key,
            '--expected-bucket-owner', account, '--if-none-match', '*',
            '--content-type', content_type, '--body', str(args.image.resolve()))

    log_group = f"/aws/lambda/{config['function_name']}"
    if args.mode == 'smoke':
        wait_for_invocation(aws, log_group, in_bucket, input_key, args.timeout)
        print(f'Durchstich erfolgreich. Passender Lambda-Aufruf in {log_group}.')
        return

    destination = args.output_dir / f'{run_id}.json'
    with TemporaryDirectory(prefix='download-', dir=args.output_dir) as temp:
        download = Path(temp) / 'result.json'
        try:
            wait_for_result(aws, account, out_bucket, result_key, download, args.timeout)
        except ProjectError as error:
            log_command = diagnostic_command(config, 'logs', 'tail',
                                             log_group, '--since', '15m')
            raise ProjectError(f'{error}\nLambda-Logs für diesen Upload prüfen: {log_command}') from error
        matches = validate_result(download)
        download.replace(destination)

    if not matches:
        print('Analyse erfolgreich. Keine bekannten Persönlichkeiten erkannt.')
    else:
        for name, confidence in matches:
            print(f'{name} – MatchConfidence: {confidence}%')
    print(f'JSON-Datei: {destination.resolve()}')


if __name__ == '__main__':
    run_main(main)
