#!/usr/bin/env bash
# Installiert beide Buckets, Lambda und Trigger per CloudFormation im Lab-Konto.
# Aufruf: bash scripts/init.sh [--config DATEI]
# Autoren: Laurin, Nicolas Rickenbach · Datum: 09.12.2026
# Erstellt mit Codex, mit Claude nach Bash übertragen (siehe docs/ki-nutzung.md).
# Quellen: https://docs.aws.amazon.com/cli/latest/reference/cloudformation/create-stack.html
#          https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/cloudformation-limits.html

source "$(dirname "$0")/common.sh"

# --- Argumente lesen --------------------------------------------------------
CONFIG=$DEFAULT_CONFIG
while (( $# )); do
    case $1 in
        --config) CONFIG=${2:?--config braucht einen Dateipfad}; shift 2 ;;
        *) die "Unbekanntes Argument: $1" ;;
    esac
done

# --- 1. Beim ersten Start die lokale Konfiguration erstellen ----------------
if [[ $CONFIG == "$DEFAULT_CONFIG" && ! -e $CONFIG ]]; then
    EXAMPLE="$ROOT/config/project.example.json"
    REGION=$(jq -r .region "$EXAMPLE")

    # ARN der vorhandenen LabRole auslesen.
    if ! aws_run iam get-role --role-name LabRole; then
        die "$ERR"$'\n''Tragt die Rolle manuell in config/project.local.json ein. Siehe README.md.'
    fi
    ROLE=$(jq -r .Role.Arn <<<"$OUT")

    # Namen aus dem Hash der Rollen-ARN: pro Lab-Konto immer gleich,
    # ohne die Kontonummer selbst zu zeigen.
    PREFIX="gbs-fr-$(printf '%s' "$ROLE" | sha256sum | cut -c1-12)"
    jq --arg role "$ROLE" --arg p "$PREFIX" '
        .lambda_role_arn = $role | .stack_name = $p | .function_name = "\($p)-analyse"
        | .in_bucket = "\($p)-in" | .out_bucket = "\($p)-out"' "$EXAMPLE" >"$TMP/config.json"

    # "ln" schlägt fehl, wenn die Datei schon existiert (z. B. paralleler Init).
    # So wird eine vorhandene Konfiguration nie überschrieben.
    ln "$TMP/config.json" "$CONFIG" 2>/dev/null &&
        echo 'Lokale Konfiguration erstellt: config/project.local.json'
fi

# --- 2. Konfiguration und Anmeldung prüfen ----------------------------------
load_config "$CONFIG"
check_identity
echo "AWS-Identität geprüft, Zielregion: $REGION"

# Bei Stackfehlern zeigt dieser Befehl die Ursache in den CloudFormation-Ereignissen.
HINT="Ursache prüfen: aws cloudformation describe-stack-events --stack-name $STACK --max-items 15 --region $REGION"

# --- 3. Vorhandenen Stack prüfen --------------------------------------------
read_stack "$STACK"
if [[ -n $STACK_JSON ]]; then
    STATUS=$(stack_field .StackStatus)
    [[ " $STACK_READY CREATE_FAILED UPDATE_FAILED " == *" $STATUS "* ]] ||
        die "Stack $STACK ist in Status $STATUS. Prüft zuerst seine Stack-Ereignisse."
    # Bucket- und Funktionsnamen lassen sich in einem bestehenden Stack nicht ändern.
    OLD_NAMES=$(stack_field '[.Parameters[] | {(.ParameterKey): .ParameterValue}] | add
                             | "\(.InBucketName) \(.OutBucketName) \(.FunctionName)"')
    [[ $OLD_NAMES == "$IN_BUCKET $OUT_BUCKET $FUNCTION" ]] ||
        die 'Für andere Komponentennamen braucht es eine separate Konfiguration mit neuem Stacknamen.'
else
    # Neuer Stack: Beide Bucketnamen müssen frei sein (404 = existiert nicht).
    for BUCKET in "$IN_BUCKET" "$OUT_BUCKET"; do
        if aws_run s3api head-bucket --bucket "$BUCKET" --expected-bucket-owner "$ACCOUNT"; then
            die "Bucket $BUCKET existiert bereits ausserhalb dieses Stacks. Wählt einen freien Namen."
        fi
        [[ $CODE == 404 ]] || die "Bucketname $BUCKET nicht als frei prüfbar: $ERR"
    done
fi

# --- 4. Vorlage vorbereiten -------------------------------------------------
# Der Lambda-Code wird direkt in die Vorlage eingesetzt (Inline-Code).
jq -cj --rawfile code "$ROOT/lambda/index.js" '.Resources.AnalyseFunction.Properties.Code.ZipFile = $code' \
    "$ROOT/infra/stack.json" >"$TMP/stack.json"
(( $(wc -c <"$TMP/stack.json") <= 51200 )) ||
    die 'CloudFormation-Vorlage überschreitet 51 200 Bytes für TemplateBody.'

# Parameter für die Vorlage (siehe "Parameters" in infra/stack.json).
PARAMS=$(jq -nc --arg rt "$RUNTIME" --arg role "$ROLE_ARN" --arg in "$IN_BUCKET" \
              --arg out "$OUT_BUCKET" --arg fn "$FUNCTION" '[
    {ParameterKey: "Runtime",       ParameterValue: $rt},
    {ParameterKey: "LambdaRoleArn", ParameterValue: $role},
    {ParameterKey: "InBucketName",  ParameterValue: $in},
    {ParameterKey: "OutBucketName", ParameterValue: $out},
    {ParameterKey: "FunctionName",  ParameterValue: $fn}]')

# Zufälliger Token: so erkennen wir später genau die Ereignisse dieses Aufrufs.
TOKEN=$(tr -d - </proc/sys/kernel/random/uuid)
ARGS=(--template-body "file://$TMP/stack.json" --disable-rollback
      --client-request-token "$TOKEN" --parameters "$PARAMS")

# --- 5. Stack erstellen oder aktualisieren ----------------------------------
if [[ -n $STACK_JSON ]]; then
    TARGET=UPDATE_COMPLETE
    if ! aws_run cloudformation update-stack --stack-name "$(stack_field .StackId)" "${ARGS[@]}"; then
        # Keine Änderung nötig: Stack ist bereits aktuell.
        if [[ $ERR == *'No updates are to be performed.'* && " $STACK_READY " == *" $STATUS "* ]]; then
            echo 'Stack entspricht bereits der Konfiguration.'
            TARGET=''
        else
            echo "$HINT" >&2; die "$ERR"
        fi
    fi
else
    TARGET=CREATE_COMPLETE
    aws_run cloudformation create-stack --stack-name "$STACK" --tags "Key=Project,Value=$STACK_TAG" "${ARGS[@]}" ||
        { echo "$HINT" >&2; die "$ERR"; }
fi

# --- 6. Warten, bis CloudFormation fertig ist (max. 15 Minuten) -------------
if [[ -n $TARGET ]]; then
    STACK_ID=$(jq -r .StackId <<<"$OUT")
    LAST=''
    END=$((SECONDS + 900))
    while :; do
        (( SECONDS < END )) || { echo "$HINT" >&2; die 'CloudFormation nach 15 Minuten noch nicht fertig.'; }
        aws_must cloudformation describe-stack-events --stack-name "$STACK_ID" --no-paginate
        # Neuestes Ereignis des Stacks selbst, das zu unserem Token gehört.
        # Ausgabe: "STATUS<Tab>GRUND", oder leer, falls noch keins da ist.
        EVENT=$(jq -r --arg t "$TOKEN" --arg id "$STACK_ID" 'first(.StackEvents[]
            | select(.ClientRequestToken == $t and .PhysicalResourceId == $id
                     and .ResourceType == "AWS::CloudFormation::Stack")
            | "\(.ResourceStatus)\t\(.ResourceStatusReason // "siehe Stack-Ereignisse")") // ""' <<<"$OUT")
        IFS=$'\t' read -r STATUS REASON <<<"$EVENT"
        [[ -n $STATUS && $STATUS != "$LAST" ]] && echo "Stack-Status: $STATUS"
        LAST=$STATUS

        if [[ $STATUS == "$TARGET" ]]; then
            read_stack "$STACK_ID"
            [[ $(stack_field .StackStatus) == "$TARGET" ]] && break
        elif [[ -n $STATUS && $STATUS != *_IN_PROGRESS ]]; then
            echo "$HINT" >&2
            die "CloudFormation meldet $STATUS: $REASON"
        fi
        sleep 5
    done
fi

# --- 7. Ergebnis anzeigen ---------------------------------------------------
echo "Stack: $(stack_field .StackName) ($(stack_field .StackStatus))"
stack_field '.Outputs[]? | "\(.OutputKey): \(.OutputValue)"'
