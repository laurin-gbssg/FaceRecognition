#!/usr/bin/env bash
# Lädt ein Bild in den In-Bucket und wartet auf das passende Ergebnis im Out-Bucket.
# Aufruf: bash scripts/test.sh [BILD] [--config DATEI] [--timeout SEKUNDEN] [--output-dir ORDNER]
# Autoren: Laurin, Nicolas Rickenbach · Datum: 09.12.2026
# Erstellt mit Codex, mit Claude nach Bash übertragen (siehe docs/ki-nutzung.md).
# Quellen: https://docs.aws.amazon.com/cli/latest/reference/s3api/put-object.html
#          https://docs.aws.amazon.com/cli/latest/reference/s3api/get-object.html

source "$(dirname "$0")/common.sh"

# --- Argumente lesen (mit Standardwerten) -----------------------------------
IMAGE="$ROOT/testbilder/jeff-bezos.jpg"
CONFIG=$DEFAULT_CONFIG
TIMEOUT=180
OUTPUT_DIR="$ROOT/results"
while (( $# )); do
    case $1 in
        --config)     CONFIG=${2:?--config braucht einen Dateipfad}; shift 2 ;;
        --timeout)    TIMEOUT=${2:?--timeout braucht Sekunden}; shift 2 ;;
        --output-dir) OUTPUT_DIR=${2:?--output-dir braucht einen Ordner}; shift 2 ;;
        -*)           die "Unbekannte Option: $1" ;;
        *)            IMAGE=$1; shift ;;
    esac
done
[[ $TIMEOUT =~ ^[0-9]+$ ]] && (( TIMEOUT >= 1 )) || die '--timeout braucht einen positiven Sekundenwert.'

# --- 1. Bildtyp an den ersten Bytes erkennen --------------------------------
[[ -f $IMAGE ]] || die "Bilddatei fehlt: $IMAGE"
MAGIC=$(od -An -N8 -tx1 "$IMAGE" | tr -d ' \n')      # erste 8 Bytes als Hex
case $MAGIC in
    89504e470d0a1a0a) CONTENT_TYPE=image/png ;;
    ffd8ff*)          CONTENT_TYPE=image/jpeg ;;
    *) die 'Die Datei beginnt weder mit einer PNG- noch mit einer JPEG-Signatur.' ;;
esac

# --- 2. Konfiguration, Anmeldung und Stack prüfen ---------------------------
load_config "$CONFIG"
check_identity
read_stack "$STACK"
[[ -n $STACK_JSON ]] || die "Stack $STACK fehlt. Zuerst bash scripts/init.sh ausführen."

# Stack muss fertig sein und genau zu unserer Konfiguration passen.
STATUS=$(stack_field .StackStatus)
ACTUAL=$(stack_field '([.Outputs[] | {(.OutputKey): .OutputValue}] | add) as $o
    | ([.Parameters[] | {(.ParameterKey): .ParameterValue}] | add) as $p
    | "\($o.InBucketName) \($o.OutBucketName) \($o.FunctionName) \($o.Runtime) \($p.LambdaRoleArn)"')
if [[ " $STACK_READY " != *" $STATUS "* || $ACTUAL != "$IN_BUCKET $OUT_BUCKET $FUNCTION $RUNTIME $ROLE_ARN" ]]; then
    die 'Stack passt nicht zum aktuellen Init-Skript oder zur Konfiguration. Init erneut ausführen.'
fi

# --- 3. Schlüssel festlegen -------------------------------------------------
# Eine Zufalls-ID pro Lauf macht jeden Upload eindeutig.
RUN_ID=$(tr -d - </proc/sys/kernel/random/uuid)
INPUT_KEY="uploads/$RUN_ID/$(basename "$IMAGE")"
(( $(printf '%s' "$INPUT_KEY" | wc -c) <= 1024 )) ||
    die 'Der S3-Schlüssel ist länger als 1024 Bytes. Verwendet einen kürzeren Dateinamen.'
# Die Lambda-Funktion berechnet denselben SHA-256-Hash (siehe lambda/index.js).
RESULT_KEY="results/$(printf '%s' "$INPUT_KEY" | sha256sum | cut -d' ' -f1).json"

echo "Lauf-ID: $RUN_ID"
echo "Eingabe: s3://$IN_BUCKET/$INPUT_KEY"
echo "Erwartetes Ergebnis: s3://$OUT_BUCKET/$RESULT_KEY"

# --- 4. Bild hochladen (löst die Lambda-Funktion aus) -----------------------
# --if-none-match '*' verhindert, dass ein vorhandenes Objekt überschrieben wird.
aws_must s3api put-object --bucket "$IN_BUCKET" --key "$INPUT_KEY" --expected-bucket-owner "$ACCOUNT" \
    --if-none-match '*' --content-type "$CONTENT_TYPE" --body "$IMAGE"

# --- 5. Auf das Ergebnis warten (alle 3 Sekunden nachsehen) -----------------
mkdir -p "$OUTPUT_DIR"
RESULT="$OUTPUT_DIR/$RUN_ID.json"
LOG_HINT="Lambda-Logs für diesen Upload prüfen: aws logs tail /aws/lambda/$FUNCTION --since 15m --region $REGION"
END=$((SECONDS + TIMEOUT))
until aws_run s3api get-object --bucket "$OUT_BUCKET" --key "$RESULT_KEY" \
          --expected-bucket-owner "$ACCOUNT" "$TMP/result.json"; do
    # NoSuchKey heisst: Lambda ist noch nicht fertig. Alles andere ist ein echter Fehler.
    [[ $CODE == NoSuchKey ]] || die "$ERR"$'\n'"$LOG_HINT"
    (( SECONDS < END )) ||
        die "Kein Ergebnis innert $TIMEOUT Sekunden: s3://$OUT_BUCKET/$RESULT_KEY"$'\n'"$LOG_HINT"
    sleep 3
done

# --- 6. Ergebnis prüfen und anzeigen ----------------------------------------
# Erwartet: zwei Listen; jeder Treffer hat einen Namen und MatchConfidence von 0 bis 100.
jq -e '(.CelebrityFaces | type == "array") and (.UnrecognizedFaces | type == "array")
       and all(.UnrecognizedFaces[]; type == "object")
       and all(.CelebrityFaces[]; type == "object"
               and (.Name | type == "string" and test("\\S"))
               and (.MatchConfidence | type == "number" and . >= 0 and . <= 100))' \
    "$TMP/result.json" >/dev/null 2>&1 || die 'Das JSON enthält keine gültige Antwort von RecognizeCelebrities.'
mv "$TMP/result.json" "$RESULT"

if jq -e '.CelebrityFaces == []' "$RESULT" >/dev/null; then
    echo 'Analyse erfolgreich. Keine bekannten Persönlichkeiten erkannt.'
else
    jq -r '.CelebrityFaces[] | "\(.Name) – MatchConfidence: \(.MatchConfidence)%"' "$RESULT"
fi
echo "JSON-Datei: $(realpath "$RESULT")"
