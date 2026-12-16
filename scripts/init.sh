#!/usr/bin/env bash
# Installiert beide Buckets, Lambda und Trigger per CloudFormation im Lab-Konto.
# Aufruf: bash scripts/init.sh [--config DATEI]
# Autoren: Laurin Polla, Nicolas Rickenbach · Datum: 09.12.2026, geändert 16.12.2026
# Erstellt mit Codex, mit Claude nach Bash übertragen und ergänzt (siehe docs/ki-nutzung.md).
# Quellen: https://docs.aws.amazon.com/cli/latest/reference/cloudformation/create-stack.html
#          https://docs.aws.amazon.com/cli/latest/reference/cloudformation/wait/

source "$(dirname "$0")/common.sh"

CONFIG=$DEFAULT_CONFIG
while (( $# )); do
    case $1 in
        --config) CONFIG=${2:?--config braucht einen Dateipfad}; shift 2 ;;
        *)        die "Unbekanntes Argument: $1" ;;   # Tippfehler nicht still ignorieren
    esac
done

# --- 1. Beim ersten Start die lokale Konfiguration erstellen ----------------
if [[ $CONFIG == "$DEFAULT_CONFIG" && ! -f $CONFIG ]]; then
    EXAMPLE="$ROOT/config/project.example.json"
    REGION=$(jq -er '.region | strings | select(length > 0)' "$EXAMPLE") ||
        die "Region fehlt in $EXAMPLE."
    # ARN der vorhandenen LabRole auslesen.
    aws_run iam get-role --role-name LabRole ||
        die "$ERR"$'\n''Tragt die Rolle manuell in config/project.local.json ein. Siehe README.md.'
    ROLE=$(jq -er '.Role.Arn | strings | select(length > 0)' <<<"$OUT") ||
        die 'LabRole hat keine Rollen-ARN geliefert.'
    # Namen aus dem Hash der Rollen-ARN: pro Lab-Konto immer gleich,
    # ohne die Kontonummer selbst zu zeigen.
    PREFIX="gbs-fr-$(printf '%s' "$ROLE" | sha256sum | cut -c1-12)"
    jq --arg role "$ROLE" --arg p "$PREFIX" '
        .lambda_role_arn = $role | .stack_name = $p | .function_name = "\($p)-analyse"
        | .in_bucket = "\($p)-in" | .out_bucket = "\($p)-out"' "$EXAMPLE" >"$TMP/project.local.json" || die 'Lokale Konfiguration konnte nicht erzeugt werden.'
    mv -- "$TMP/project.local.json" "$CONFIG" || die "Lokale Konfiguration konnte nicht gespeichert werden: $CONFIG"
    echo 'Lokale Konfiguration erstellt: config/project.local.json'
fi

# --- 2. Konfiguration und Anmeldung prüfen ----------------------------------
load_config "$CONFIG"
check_identity
echo "AWS-Identität geprüft, Zielregion: $REGION"

# --- 3. Neu erstellen oder bestehenden Stack aktualisieren? -----------------
if aws_run cloudformation describe-stacks --stack-name "$STACK"; then
    ACTION=update
    # Bucket- und Funktionsnamen lassen sich in einem bestehenden Stack nicht ändern.
    OLD_NAMES=$(jq -r '.Stacks[0].Parameters | map({(.ParameterKey): .ParameterValue}) | add
                       | "\(.InBucketName) \(.OutBucketName) \(.FunctionName)"' <<<"$OUT")
    [[ $OLD_NAMES == "$IN_BUCKET $OUT_BUCKET $FUNCTION" ]] ||
        die 'Für andere Komponentennamen braucht es eine eigene Konfiguration mit neuem Stacknamen.'
elif [[ $ERR == *'does not exist'* ]]; then
    ACTION=create
    # Bucketnamen sind weltweit eindeutig: Beide müssen frei sein (404 = existiert nicht).
    for BUCKET in "$IN_BUCKET" "$OUT_BUCKET"; do
        aws_run s3api head-bucket --bucket "$BUCKET" &&
            die "Bucket $BUCKET existiert bereits. Wählt einen freien Namen."
        [[ $CODE == 404 ]] || die "Bucketname $BUCKET nicht als frei prüfbar: $ERR"
    done
else
    die "$ERR"
fi

# --- 4. Vorlage vorbereiten -------------------------------------------------
# Der Lambda-Code wird direkt in die Vorlage eingesetzt (Inline-Code).
jq --rawfile code "$ROOT/lambda/index.js" '.Resources.AnalyseFunction.Properties.Code.ZipFile = $code' \
    "$ROOT/infra/stack.json" >"$TMP/stack.json" || die 'CloudFormation-Vorlage konnte nicht erzeugt werden.'

# Werte für die Parameter der Vorlage (siehe "Parameters" in infra/stack.json).
PARAMS=$(jq -nc --arg rt "$RUNTIME" --arg role "$ROLE_ARN" --arg in "$IN_BUCKET" \
              --arg out "$OUT_BUCKET" --arg fn "$FUNCTION" '[
    {ParameterKey: "Runtime",       ParameterValue: $rt},
    {ParameterKey: "LambdaRoleArn", ParameterValue: $role},
    {ParameterKey: "InBucketName",  ParameterValue: $in},
    {ParameterKey: "OutBucketName", ParameterValue: $out},
    {ParameterKey: "FunctionName",  ParameterValue: $fn}]')

# --- 5. Stack erstellen oder aktualisieren und auf das Ende warten ----------
# --disable-rollback behält bei Fehlern die bereits erstellten Ressourcen.
if aws_run cloudformation "$ACTION-stack" --stack-name "$STACK" \
        --template-body "file://$TMP/stack.json" --parameters "$PARAMS" --disable-rollback; then
    echo "CloudFormation läuft ($ACTION), bitte warten ..."
    aws --region "$REGION" cloudformation wait "stack-$ACTION-complete" --stack-name "$STACK" ||
        die "CloudFormation fehlgeschlagen. Ursache: aws cloudformation describe-stack-events --stack-name $STACK --max-items 15 --region $REGION"
elif [[ $ERR == *'No updates are to be performed.'* ]]; then
    echo 'Stack entspricht bereits der Konfiguration.'      # Wiederholter Aufruf ohne Änderung
else
    die "$ERR"
fi

# --- 6. Namen der Komponenten ausgeben --------------------------------------
aws_must cloudformation describe-stacks --stack-name "$STACK"
jq -r '.Stacks[0] | "Stack: \(.StackName) (\(.StackStatus))", (.Outputs[] | "\(.OutputKey): \(.OutputValue)")' <<<"$OUT"
