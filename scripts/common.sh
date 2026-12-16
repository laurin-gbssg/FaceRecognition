# Gemeinsame Funktionen für init.sh und test.sh (wird mit "source" geladen).
# Autoren: Laurin Polla, Nicolas Rickenbach · Datum: 09.12.2026, geändert 16.12.2026
# Erstellt mit Codex, mit Claude nach Bash übertragen (siehe docs/ki-nutzung.md).
# Quelle: https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-using.html

set -u -o pipefail                     # Ungesetzte Variablen und Pipe-Fehler erkennen

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)   # Projektordner
DEFAULT_CONFIG="$ROOT/config/project.local.json"

# Temporärer Ordner, wird beim Beenden automatisch gelöscht.
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# Fehlermeldung ausgeben und mit Exitcode 1 beenden.
die() {
    echo "Fehler: $*" >&2
    exit 1
}

for tool in aws jq; do
    command -v "$tool" >/dev/null || die "$tool fehlt. Siehe Inbetriebnahme in README.md."
done

# Führt einen AWS-CLI-Befehl aus (max. 60 Sekunden).
#   Erfolg: Antwort (JSON) steht in $OUT
#   Fehler: Meldung in $ERR, AWS-Fehlercode (z. B. NoSuchKey) in $CODE
aws_run() {
    CODE=''
    OUT=$(AWS_CLI_ERROR_FORMAT=legacy timeout 60 aws --region "$REGION" --no-cli-pager \
              --output json "$@" 2>"$TMP/err") && return 0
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

# Liest die Konfiguration in die Variablen
# REGION, RUNTIME, ROLE_ARN, STACK, FUNCTION, IN_BUCKET und OUT_BUCKET.
load_config() {
    [[ -f $1 ]] || die "Konfigurationsdatei fehlt: $1"
    local values
    # Alle Felder müssen gefüllte Texte sein, sonst liefert jq nichts und -e meldet einen Fehler.
    values=$(jq -er '[.region, .runtime, .lambda_role_arn, .stack_name, .function_name, .in_bucket, .out_bucket]
                     | select(all(type == "string" and . != "")) | join(" ")' "$1" 2>/dev/null) ||
        die "$1 braucht alle Felder aus config/project.example.json. Siehe README.md."
    read -r REGION RUNTIME ROLE_ARN STACK FUNCTION IN_BUCKET OUT_BUCKET <<<"$values"
    [[ $IN_BUCKET != "$OUT_BUCKET" ]] || die 'In- und Out-Bucket brauchen unterschiedliche Namen.'
}

# Prüft die Lab-Anmeldung und ob die Lambda-Rolle zum selben Konto gehört.
check_identity() {
    aws_must sts get-caller-identity
    local account
    account=$(jq -r .Account <<<"$OUT")            # 12-stellige Kontonummer
    # Aufbau einer Rollen-ARN: arn:aws:iam::KONTO:role/NAME
    [[ $ROLE_ARN == *":$account:role/"* ]] ||
        die 'Die konfigurierte Lambda-Rolle passt nicht zum aktiven Lab-Konto.'
}
