"""Gemeinsame Konfiguration und AWS-CLI-Aufrufe für Linux.

Erstellt mit Codex am 09.12.2026. Quellen und Projektbeiträge siehe docs/.
"""

import json
import os
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_CONFIG = ROOT / 'config/project.local.json'
STACK_TAG = 'gbs346-face-recognition-v1'
STACK_READY = {'CREATE_COMPLETE', 'UPDATE_COMPLETE', 'UPDATE_ROLLBACK_COMPLETE'}
PARAMETERS = {
    'Runtime': 'runtime', 'LambdaRoleArn': 'lambda_role_arn',
    'InBucketName': 'in_bucket', 'OutBucketName': 'out_bucket',
    'FunctionName': 'function_name',
}


class ProjectError(Exception):
    """Ein Fehler, der als verständliche CLI-Meldung ausgegeben wird."""


class AwsError(ProjectError):
    def __init__(self, operation, message):
        super().__init__(f'{operation}: {message.strip()}')
        code = re.search(r'An error occurred \(([^)]+)\) when calling the', message)
        self.code = code[1] if code else None


def load_config(path):
    config = json.loads(path.read_text(encoding='utf-8'))
    patterns = {
        'region': r'[a-z]{2}(?:-[a-z0-9]+)+-[0-9]+',
        'runtime': r'nodejs[0-9]+\.x',
        'lambda_role_arn': r'arn:aws[a-z0-9-]*:iam::[0-9]{12}:role/[A-Za-z0-9+=,.@_/-]+',
        'stack_name': r'[A-Za-z][A-Za-z0-9-]{0,127}',
        'function_name': r'[A-Za-z0-9_-]{1,64}',
        'in_bucket': r'[a-z0-9][a-z0-9-]{1,61}[a-z0-9]',
        'out_bucket': r'[a-z0-9][a-z0-9-]{1,61}[a-z0-9]',
    }
    if not isinstance(config, dict) or set(config) != set(patterns):
        raise ProjectError(f'{path} muss genau diese Felder enthalten: {", ".join(patterns)}')
    for field, pattern in patterns.items():
        if not isinstance(config[field], str) or not re.fullmatch(pattern, config[field]):
            raise ProjectError(f'Ungültiger Wert für {field} in {path}. Siehe README.md.')
    for field in ('in_bucket', 'out_bucket'):
        name = config[field]
        if name.startswith(('xn--', 'sthree-', 'amzn-s3-demo-')) or name.endswith(
            ('-s3alias', '--ol-s3', '--x-s3', '--table-s3', '-an')
        ):
            raise ProjectError(f'Reservierter S3-Bucketname in {field}: {name}')
    if config['in_bucket'] == config['out_bucket']:
        raise ProjectError('In- und Out-Bucket brauchen unterschiedliche Namen.')
    return config


class Aws:
    """Ruft AWS CLI v2 mit der Region aus der gemeinsamen Konfiguration auf."""

    def __init__(self, region):
        binary = shutil.which('aws')
        if binary is None:
            raise ProjectError('AWS CLI v2 fehlt im PATH.')
        version = subprocess.run([binary, '--version'], capture_output=True, text=True, timeout=15)
        if version.returncode or 'aws-cli/2.' not in version.stdout + version.stderr:
            raise ProjectError('AWS CLI v2 erforderlich. Prüft aws --version.')
        self.prefix = [binary, '--region', region, '--no-cli-pager', '--no-cli-auto-prompt']
        self.environment = {**os.environ, 'AWS_CLI_ERROR_FORMAT': 'legacy'}

    def run(self, service, operation, *arguments, timeout=60):
        command = [*self.prefix, '--output', 'json', service, operation, *arguments]
        try:
            call = subprocess.run(command, capture_output=True, encoding='utf-8', errors='replace',
                                  env=self.environment, timeout=timeout)
        except subprocess.TimeoutExpired as error:
            raise ProjectError(f'{service} {operation}: kein Abschluss innert {timeout:g} Sekunden.') from error
        if call.returncode:
            raise AwsError(f'{service} {operation}', call.stderr or call.stdout or f'Exitcode {call.returncode}')
        return json.loads(call.stdout) if call.stdout.strip() else None

    def identity(self, config):
        identity = self.run('sts', 'get-caller-identity')
        role_parts = config['lambda_role_arn'].split(':')
        if role_parts[4] != identity['Account'] or role_parts[1] != identity['Arn'].split(':')[1]:
            raise ProjectError('Die konfigurierte Lambda-Rolle passt nicht zum aktiven Lab-Konto.')
        return identity['Account']

    def stack(self, name, allow_missing=False):
        try:
            stack = self.run('cloudformation', 'describe-stacks', '--stack-name', name)['Stacks'][0]
        except AwsError as error:
            if allow_missing and error.code == 'ValidationError' and f'Stack with id {name} does not exist' in str(error):
                return None
            raise
        tags = {item['Key']: item['Value'] for item in stack.get('Tags', [])}
        if tags.get('Project') != STACK_TAG:
            raise ProjectError(f'Stack {name} existiert ohne Projektkennung. Wählt einen freien Stacknamen.')
        return stack


def outputs(stack):
    return {item['OutputKey']: item['OutputValue'] for item in stack.get('Outputs', [])}


def diagnostic_command(config, service, operation, *args):
    return shlex.join(['aws', service, operation, *args, '--region', config['region']])


def run_main(main):
    try:
        main()
    except (ProjectError, OSError, ValueError, subprocess.TimeoutExpired) as error:
        print(f'Fehler: {error}', file=sys.stderr)
        sys.exit(1)
