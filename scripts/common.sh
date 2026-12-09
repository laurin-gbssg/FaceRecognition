# Gemeinsame Funktionen für init.sh und test.sh (wird mit "source" geladen).
# Autoren: Laurin, Nicolas Rickenbach · Datum: 09.12.2026
# Erstellt mit Codex, mit Claude nach Bash übertragen (siehe docs/ki-nutzung.md).
# Quelle: https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-using.html

set -u -o pipefail                     # Ungesetzte Variablen und Pipe-Fehler erkennen

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)   # Projektordner
DEFAULT_CONFIG="$ROOT/config/project.local.json"
STACK_TAG='gbs346-face-recognition-v1'                   # Kennzeichnet unseren Stack
STACK_READY='CREATE_COMPLETE UPDATE_COMPLETE UPDATE_ROLLBACK_COMPLETE'

# Temporärer Ordner, wird beim Beenden automatisch gelöscht.
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# Fehlermeldung ausgeben und mit Exitcode 1 beenden.
die() {
    echo "Fehler: $*" >&2
    exit 1
}

# Benötigte Programme prüfen.
for tool in aws jq sha256sum; do
    command -v "$tool" >/dev/null || die "$tool fehlt. Ubuntu: sudo apt install jq (AWS CLI v2 separat)."
done
[[ $(aws --version 2>&1) == aws-cli/2.* ]] || die 'AWS CLI v2 erforderlich. Prüft aws --version.'

# Führt einen AWS-CLI-Befehl aus.
#   Erfolg: Antwort (JSON) steht in $OUT
#   Fehler: Meldung in $ERR, AWS-Fehlercode (z. B. NoSuchKey) in $CODE
aws_run() {
    CODE=''
    if OUT=$(AWS_CLI_ERROR_FORMAT=legacy timeout 60 aws --region "$REGION" --no-cli-pager \
                 --output json "$@" 2>"$TMP/err"); then
        return 0
    fi
    # grep . entfernt die Leerzeilen, die AWS vor die Meldung setzt.
    ERR="$1 $2: $(grep . "$TMP/err" || echo 'kein Abschluss innert 60 Sekunden.')"
    # Den Code aus "An error occurred (CODE) when calling ..." herauslesen.
    [[ $ERR =~ An\ error\ occurred\ \(([^\)]+)\) ]] && CODE=${BASH_REMATCH[1]}
    return 1
}

# Wie aws_run, bricht aber bei jedem Fehler ab.
aws_must() {
    aws_run "$@" || die "$ERR"
}

# Liest die Konfiguration und prüft jeden Wert.
# Danach gibt es die Variablen REGION, RUNTIME, ROLE_ARN, STACK, FUNCTION, IN_BUCKET, OUT_BUCKET.
load_config() {
    local file=$1
    [[ -f $file ]] || die "Konfigurationsdatei fehlt: $file"
    jq -e 'keys == ["function_name","in_bucket","lambda_role_arn","out_bucket","region","runtime","stack_name"]' \
        "$file" >/dev/null 2>&1 || die "$file muss genau die Felder aus config/project.example.json enthalten."

    # check FELD REGEX: Wert lesen und mit dem Muster vergleichen.
    check() {
        local value
        value=$(jq -r ".$1" "$file")
        [[ $value =~ ^$2$ ]] || die "Ungültiger Wert für $1 in $file. Siehe README.md."
        echo "$value"
    }
    local bucket='[a-z0-9][a-z0-9-]{1,61}[a-z0-9]'   # S3-Regel: 3–63 Zeichen
    REGION=$(check region '[a-z]{2}(-[a-z0-9]+)+-[0-9]+') || exit 1
    RUNTIME=$(check runtime 'nodejs[0-9]+\.x') || exit 1
    ROLE_ARN=$(check lambda_role_arn 'arn:aws[a-z0-9-]*:iam::[0-9]{12}:role/[A-Za-z0-9+=,.@_/-]+') || exit 1
    STACK=$(check stack_name '[A-Za-z][A-Za-z0-9-]{0,127}') || exit 1
    FUNCTION=$(check function_name '[A-Za-z0-9_-]{1,64}') || exit 1
    IN_BUCKET=$(check in_bucket "$bucket") || exit 1
    OUT_BUCKET=$(check out_bucket "$bucket") || exit 1

    # Von AWS reservierte Anfänge und Endungen sind nicht erlaubt.
    for name in "$IN_BUCKET" "$OUT_BUCKET"; do
        case $name in
            xn--* | sthree-* | amzn-s3-demo-* | *-s3alias | *--ol-s3 | *--x-s3 | *--table-s3 | *-an)
                die "Reservierter S3-Bucketname: $name" ;;
        esac
    done
    [[ $IN_BUCKET != "$OUT_BUCKET" ]] || die 'In- und Out-Bucket brauchen unterschiedliche Namen.'
}

# Prüft, ob die angemeldete Lab-Identität zum Konto der Lambda-Rolle passt.
# Setzt ACCOUNT (12-stellige Kontonummer).
check_identity() {
    aws_must sts get-caller-identity
    ACCOUNT=$(jq -r .Account <<<"$OUT")
    local partition
    partition=$(jq -r .Arn <<<"$OUT" | cut -d: -f2)          # meist "aws"
    # Aufbau einer Rollen-ARN: arn:PARTITION:iam::KONTO:role/NAME
    [[ $(cut -d: -f5 <<<"$ROLE_ARN") == "$ACCOUNT" && $(cut -d: -f2 <<<"$ROLE_ARN") == "$partition" ]] ||
        die 'Die konfigurierte Lambda-Rolle passt nicht zum aktiven Lab-Konto.'
}

# Liest einen Stack nach $STACK_JSON. Fehlt er, bleibt $STACK_JSON leer.
read_stack() {
    STACK_JSON=''
    if ! aws_run cloudformation describe-stacks --stack-name "$1"; then
        [[ $ERR == *"Stack with id $1 does not exist"* ]] && return 0
        die "$ERR"
    fi
    STACK_JSON=$(jq -c '.Stacks[0]' <<<"$OUT")
    # Nur Stacks mit unserem Projekt-Tag dürfen verwendet werden.
    [[ $(jq -r '.Tags[]? | select(.Key == "Project") | .Value' <<<"$STACK_JSON") == "$STACK_TAG" ]] ||
        die "Stack $1 existiert ohne Projektkennung. Wählt einen freien Stacknamen."
}

# Kurzform, um ein Feld aus $STACK_JSON zu lesen, z. B. stack_field .StackStatus
stack_field() {
    jq -r "$1" <<<"$STACK_JSON"
}
