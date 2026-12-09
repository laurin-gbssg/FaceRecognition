# Gemeinsame Konfiguration und AWS-CLI-Aufrufe für Linux.
#
# Erstellt mit Codex am 09.12.2026, mit Claude nach Bash übertragen.
# Quellen und Projektbeiträge siehe docs/.
#
# Wird von init.sh und test.sh mit `source` eingebunden.

set -u -o pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DEFAULT_CONFIG="$ROOT/config/project.local.json"
STACK_TAG='gbs346-face-recognition-v1'
STACK_READY=(CREATE_COMPLETE UPDATE_COMPLETE UPDATE_ROLLBACK_COMPLETE)
# CloudFormation-Parameter und zugehöriges Konfigurationsfeld, in fester Reihenfolge.
PARAMETER_KEYS=(Runtime LambdaRoleArn InBucketName OutBucketName FunctionName)
PARAMETER_FIELDS=(runtime lambda_role_arn in_bucket out_bucket function_name)
CONFIG_FIELDS=(region runtime lambda_role_arn stack_name function_name in_bucket out_bucket)

# Zeilen, die vor einer Fehlermeldung auf stderr erscheinen (z. B. Diagnosebefehl).
DIE_HINT=''
# Verzeichnisse, die beim Beenden entfernt werden.
CLEANUP_DIRS=()

cleanup() {
    local dir
    for dir in "${CLEANUP_DIRS[@]+"${CLEANUP_DIRS[@]}"}"; do
        rm -rf -- "$dir"
    done
}
trap cleanup EXIT

die() {
    [[ -n $DIE_HINT ]] && printf '%s\n' "$DIE_HINT" >&2
    printf 'Fehler: %s\n' "$*" >&2
    exit 1
}

usage_error() {  # Wie argparse: Nutzung und Meldung auf stderr, Exitcode 2.
    printf '%s\n%s: error: %s\n' "$USAGE" "$(basename "$0")" "$1" >&2
    exit 2
}

require_tools() {
    local tool
    for tool in jq sha256sum timeout realpath; do
        command -v "$tool" >/dev/null 2>&1 || die "$tool fehlt im PATH. Unter Ubuntu: sudo apt install jq coreutils"
    done
}

in_list() {  # in_list WERT ELEMENT...
    local needle=$1 item
    shift
    for item in "$@"; do
        [[ $item == "$needle" ]] && return 0
    done
    return 1
}

# Liefert einen Wert wie shlex.quote, damit Diagnosebefehle kopierbar bleiben.
shell_quote() {
    if [[ $1 =~ ^[A-Za-z0-9@%+=:,./_-]+$ ]]; then
        printf '%s' "$1"
    else
        printf "'%s'" "${1//\'/\'\"\'\"\'}"
    fi
}

diagnostic_command() {  # diagnostic_command SERVICE OPERATION ARG...
    local out='aws' arg
    for arg in "$@" --region "$CFG_region"; do
        out+=" $(shell_quote "$arg")"
    done
    printf '%s' "$out"
}

sha256_hex() {
    printf '%s' "$1" | sha256sum | cut -d' ' -f1
}

new_run_id() {  # 32 Hexzeichen wie uuid4().hex
    local uuid
    if [[ -r /proc/sys/kernel/random/uuid ]]; then
        uuid=$(</proc/sys/kernel/random/uuid)
        printf '%s' "${uuid//-/}"
    else
        od -An -N16 -tx1 /dev/urandom | tr -d ' \n'
    fi
}

# Liest und prüft die Konfiguration. Die Werte landen in CFG_<feld>.
load_config() {
    local path=$1 field value pattern name
    [[ -f $path ]] || die "Konfigurationsdatei fehlt: $path"
    jq -e . "$path" >/dev/null 2>&1 || die "$path enthält kein gültiges JSON."
    local expected
    expected=$(printf '%s\n' "${CONFIG_FIELDS[@]}" | jq -R . | jq -sc 'sort')
    if ! jq -e --argjson keys "$expected" 'type == "object" and (keys == $keys)' "$path" >/dev/null; then
        local joined
        joined=$(IFS=,; printf '%s' "${CONFIG_FIELDS[*]}")
        die "$path muss genau diese Felder enthalten: ${joined//,/, }"
    fi

    local LC_ALL=C
    declare -A patterns=(
        [region]='^[a-z]{2}(-[a-z0-9]+)+-[0-9]+$'
        [runtime]='^nodejs[0-9]+\.x$'
        [lambda_role_arn]='^arn:aws[a-z0-9-]*:iam::[0-9]{12}:role/[A-Za-z0-9+=,.@_/-]+$'
        [stack_name]='^[A-Za-z][A-Za-z0-9-]{0,127}$'
        [function_name]='^[A-Za-z0-9_-]{1,64}$'
        [in_bucket]='^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$'
        [out_bucket]='^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$'
    )
    for field in "${CONFIG_FIELDS[@]}"; do
        # Nur Zeichenketten ohne Zeilenumbruch und NUL lassen sich verlustfrei übernehmen.
        if ! value=$(jq -je --arg f "$field" \
                '.[$f] | if type == "string" and (explode | any(. == 0 or . == 10) | not)
                         then . else error("ungültig") end' "$path" 2>/dev/null) ||
           [[ ! $value =~ ${patterns[$field]} ]]; then
            die "Ungültiger Wert für $field in $path. Siehe README.md."
        fi
        printf -v "CFG_$field" '%s' "$value"
    done
    local variable
    for field in in_bucket out_bucket; do
        variable="CFG_$field"
        name=${!variable}
        if [[ $name == xn--* || $name == sthree-* || $name == amzn-s3-demo-* ||
              $name == *-s3alias || $name == *--ol-s3 || $name == *--x-s3 ||
              $name == *--table-s3 || $name == *-an ]]; then
            die "Reservierter S3-Bucketname in $field: $name"
        fi
    done
    [[ $CFG_in_bucket != "$CFG_out_bucket" ]] || die 'In- und Out-Bucket brauchen unterschiedliche Namen.'
}

# Prüft AWS CLI v2 und merkt sich die Region für alle weiteren Aufrufe.
aws_init() {
    AWS_REGION_ARG=$1
    AWS_BIN=$(command -v aws) || die 'AWS CLI v2 fehlt im PATH.'
    local version
    version=$(timeout 15 "$AWS_BIN" --version 2>&1) && [[ $version == *aws-cli/2.* ]] ||
        die 'AWS CLI v2 erforderlich. Prüft aws --version.'
}

# aws_run [--timeout SEKUNDEN] SERVICE OPERATION ARG...
# Erfolg: Rückgabe 0, Ausgabe in AWS_OUT.
# Fehler: Rückgabe 1, Meldung in AWS_ERR, AWS-Fehlercode (falls vorhanden) in AWS_CODE.
aws_run() {
    local limit=60
    if [[ $1 == --timeout ]]; then
        limit=$2
        shift 2
    fi
    local service=$1 operation=$2
    shift 2
    local errfile rc=0
    errfile=$(mktemp)
    AWS_OUT=$(AWS_CLI_ERROR_FORMAT=legacy timeout "$limit" "$AWS_BIN" --region "$AWS_REGION_ARG" \
        --no-cli-pager --no-cli-auto-prompt --output json "$service" "$operation" "$@" 2>"$errfile") || rc=$?
    local stderr
    stderr=$(<"$errfile")
    rm -f -- "$errfile"
    AWS_CODE=''
    AWS_ERR=''
    (( rc == 0 )) && return 0
    if (( rc == 124 )); then
        AWS_ERR="$service $operation: kein Abschluss innert $limit Sekunden."
        return 1
    fi
    local message=${stderr:-${AWS_OUT:-Exitcode $rc}}
    # Führende und folgende Leerzeichen entfernen wie str.strip().
    message="${message#"${message%%[![:space:]]*}"}"
    message="${message%"${message##*[![:space:]]}"}"
    AWS_ERR="$service $operation: $message"
    if [[ $message =~ An\ error\ occurred\ \(([^\)]+)\)\ when\ calling\ the ]]; then
        AWS_CODE=${BASH_REMATCH[1]}
    fi
    return 1
}

# Wie aws_run, bricht aber bei jedem Fehler ab.
aws_must() {
    aws_run "$@" || die "$AWS_ERR"
}

# Prüft die Lab-Identität gegen die konfigurierte Rolle. Ergebnis in ACCOUNT.
aws_identity() {
    aws_must sts get-caller-identity
    local arn
    ACCOUNT=$(jq -r '.Account' <<<"$AWS_OUT")
    arn=$(jq -r '.Arn' <<<"$AWS_OUT")
    local -a role_parts identity_parts
    IFS=: read -r -a role_parts <<<"$CFG_lambda_role_arn"
    IFS=: read -r -a identity_parts <<<"$arn"
    if [[ ${role_parts[4]} != "$ACCOUNT" || ${role_parts[1]} != "${identity_parts[1]:-}" ]]; then
        die 'Die konfigurierte Lambda-Rolle passt nicht zum aktiven Lab-Konto.'
    fi
}

# aws_stack NAME [allow_missing]
# Liest den Stack nach STACK_JSON. Mit allow_missing ist STACK_JSON leer, wenn er fehlt.
aws_stack() {
    local name=$1 allow_missing=${2:-}
    STACK_JSON=''
    if ! aws_run cloudformation describe-stacks --stack-name "$name"; then
        if [[ -n $allow_missing && $AWS_CODE == ValidationError &&
              $AWS_ERR == *"Stack with id $name does not exist"* ]]; then
            return 0
        fi
        die "$AWS_ERR"
    fi
    STACK_JSON=$(jq -c '.Stacks[0]' <<<"$AWS_OUT")
    local tag
    tag=$(jq -r '[.Tags // [] | .[] | select(.Key == "Project") | .Value][0] // ""' <<<"$STACK_JSON")
    [[ $tag == "$STACK_TAG" ]] ||
        die "Stack $name existiert ohne Projektkennung. Wählt einen freien Stacknamen."
}

# Gibt die Stack-Outputs als JSON-Objekt aus.
stack_outputs() {
    jq -c '[.Outputs // [] | .[] | {(.OutputKey): .OutputValue}] | add // {}' <<<"$1"
}
