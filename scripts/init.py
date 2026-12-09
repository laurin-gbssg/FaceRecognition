"""Installiert beide Buckets, Lambda und Trigger im angegebenen Lab-Konto.

Erstellt mit Codex am 09.12.2026. CloudFormation-Quellen siehe docs/architektur.md.
"""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import time
from uuid import uuid4

from common import (
    Aws, AwsError, DEFAULT_CONFIG, PARAMETERS, ProjectError, ROOT, STACK_READY,
    STACK_TAG, diagnostic_command, load_config, outputs, run_main,
)


def create_lab_config():
    """Erstellt beim ersten Start eine lokale Konfiguration für die LabRole."""
    config = json.loads((ROOT / 'config/project.example.json').read_text(encoding='utf-8'))
    aws = Aws(config['region'])
    try:
        role = aws.run('iam', 'get-role', '--role-name', 'LabRole')['Role']['Arn']
    except AwsError as error:
        if error.code in {'AccessDenied', 'AccessDeniedException', 'NoSuchEntity'}:
            raise ProjectError(f'{error}\nTragt die Rolle manuell in config/project.local.json ein. Siehe README.md.') from error
        raise
    config['lambda_role_arn'] = role
    # Die Rollen-ARN enthält das Konto. So verwendet ein frischer Klon im
    # selben Lab dieselben Namen, ohne die Kontonummer im Namen offenzulegen.
    prefix = f'gbs-fr-{sha256(role.encode()).hexdigest()[:12]}'
    config.update(stack_name=prefix, function_name=f'{prefix}-analyse',
                  in_bucket=f'{prefix}-in', out_bucket=f'{prefix}-out')
    # Erst die fertige Datei verlinken. Ein gleichzeitiger Init oder eine
    # vorhandene manuelle Konfiguration behält dadurch seine Einstellungen.
    with TemporaryDirectory(prefix='.init-', dir=DEFAULT_CONFIG.parent) as temp:
        draft = Path(temp) / DEFAULT_CONFIG.name
        draft.write_text(json.dumps(config, indent=2) + '\n', encoding='utf-8')
        try:
            DEFAULT_CONFIG.hardlink_to(draft)
        except FileExistsError:
            return
    print('Lokale Konfiguration erstellt: config/project.local.json', flush=True)


def render_template(path):
    template = json.loads((ROOT / 'infra/stack.json').read_text(encoding='utf-8'))
    code = (ROOT / 'lambda/index.js').read_text(encoding='utf-8')
    template['Resources']['AnalyseFunction']['Properties']['Code']['ZipFile'] = code
    body = json.dumps(template).encode('utf-8')
    if len(body) > 51_200:
        raise ProjectError('CloudFormation-Vorlage überschreitet 51 200 Bytes für TemplateBody.')
    path.write_bytes(body)


def wait_for_stack(aws, stack_id, token, final_status):
    deadline = time.monotonic() + 900
    previous = None
    while time.monotonic() < deadline:
        # Der Token grenzt das aktuelle Update von alten Erfolgsmeldungen ab.
        events = aws.run('cloudformation', 'describe-stack-events', '--stack-name', stack_id,
                         '--no-paginate')['StackEvents']
        event = next((item for item in events
                      if item.get('ClientRequestToken') == token and item.get('PhysicalResourceId') == stack_id
                      and item['ResourceType'] == 'AWS::CloudFormation::Stack'), None)
        if event:
            status = event['ResourceStatus']
            if status != previous:
                print(f'Stack-Status: {status}', flush=True)
                previous = status
            if status == final_status:
                stack = aws.stack(stack_id)
                if stack['StackStatus'] == final_status:
                    return stack
            elif not status.endswith('_IN_PROGRESS'):
                reason = event.get('ResourceStatusReason', 'siehe Stack-Ereignisse')
                raise ProjectError(f'CloudFormation meldet {status}: {reason}')
        time.sleep(5)
    raise ProjectError('CloudFormation nach 15 Minuten noch nicht fertig. Stack-Ereignisse prüfen.')


def check_free_buckets(aws, account, config):
    # Vor einer Neuanlage darf auch ein gleichnamiger Bucket im eigenen Konto
    # nicht übernommen werden. Ein 403 kann ein fremder Bucket sein.
    for name in (config['in_bucket'], config['out_bucket']):
        try:
            aws.run('s3api', 'head-bucket', '--bucket', name, '--expected-bucket-owner', account)
        except AwsError as error:
            if error.code in {'404', 'NotFound', 'NoSuchBucket'}:
                continue
            raise ProjectError(f'Bucketname {name} nicht als frei prüfbar: {error}') from error
        raise ProjectError(f'Bucket {name} existiert bereits ausserhalb dieses Stacks. Wählt einen freien Namen.')


def install(aws, account, config):
    name = config['stack_name']
    stack = aws.stack(name, allow_missing=True)
    parameters = {parameter: config[key] for parameter, key in PARAMETERS.items()}
    if stack:
        status = stack['StackStatus']
        if status not in STACK_READY | {'CREATE_FAILED', 'UPDATE_FAILED'}:
            raise ProjectError(f'Stack {name} ist in Status {status}. Prüft zuerst seine Stack-Ereignisse.')
        old = {entry['ParameterKey']: entry['ParameterValue'] for entry in stack['Parameters']}
        names = {'InBucketName', 'OutBucketName', 'FunctionName'}
        if any(old.get(field) != parameters[field] for field in names):
            raise ProjectError('Für andere Komponentennamen braucht es eine separate Konfiguration mit neuem Stacknamen.')
    else:
        check_free_buckets(aws, account, config)

    with TemporaryDirectory(prefix='face-recognition-') as temp:
        template_path = Path(temp) / 'stack.json'
        render_template(template_path)
        token = uuid4().hex
        arguments = [
            '--stack-name', stack['StackId'] if stack else name,
            '--template-body', f'file://{template_path}', '--disable-rollback',
            '--client-request-token', token,
            '--parameters', json.dumps([
                {'ParameterKey': key, 'ParameterValue': value} for key, value in parameters.items()
            ]),
        ]
        if not stack:
            arguments.extend(['--tags', f'Key=Project,Value={STACK_TAG}'])
        operation = 'update-stack' if stack else 'create-stack'
        try:
            change = aws.run('cloudformation', operation, *arguments)
        except AwsError as error:
            if (stack and status in STACK_READY and error.code == 'ValidationError' and
                    'No updates are to be performed.' in str(error)):
                print('Stack entspricht bereits der Konfiguration.')
                return stack
            raise
        target = 'UPDATE_COMPLETE' if stack else 'CREATE_COMPLETE'
        return wait_for_stack(aws, change['StackId'], token, target)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--config', type=Path, default=DEFAULT_CONFIG)
    args = parser.parse_args()
    try:
        config = load_config(args.config)
    except FileNotFoundError:
        if args.config != DEFAULT_CONFIG:
            raise
        create_lab_config()
        config = load_config(DEFAULT_CONFIG)
    aws = Aws(config['region'])
    account = aws.identity(config)
    print(f"AWS-Identität geprüft, Zielregion: {config['region']}", flush=True)
    try:
        stack = install(aws, account, config)
    except ProjectError:
        print('Bei einem fehlgeschlagenen Stack-Vorgang die AWS-Ursache hier prüfen:', file=sys.stderr)
        print(diagnostic_command(config, 'cloudformation', 'describe-stack-events',
                                 '--stack-name', config['stack_name'], '--max-items', '15'), file=sys.stderr)
        raise
    print(f"Stack: {stack['StackName']} ({stack['StackStatus']})")
    for name, value in outputs(stack).items():
        print(f'{name}: {value}')


if __name__ == '__main__':
    run_main(main)
