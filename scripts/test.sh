#!/usr/bin/env bash
# Lädt ein Bild in den In-Bucket, wartet auf das Ergebnis im Out-Bucket und zeigt die Treffer.
# Aufruf: bash scripts/test.sh [BILD] [--config DATEI] [--timeout SEKUNDEN] [--output-dir ORDNER]
# Autoren: Laurin Polla, Nicolas Rickenbach · Datum: 09.12.2026, geändert 16.12.2026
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
[[ $TIMEOUT =~ ^[1-9][0-9]*$ ]] || die '--timeout braucht einen positiven Sekundenwert.'

# --- 1. Nur JPEG und PNG zulassen (Rekognition unterstützt nur diese) -------
[[ -f $IMAGE ]] || die "Bilddatei fehlt: $IMAGE"
case $(od -An -N4 -tx1 "$IMAGE" | tr -d ' \n') in   # erste 4 Bytes als Hex
    89504e47) CONTENT_TYPE=image/png ;;
    ffd8ff*)  CONTENT_TYPE=image/jpeg ;;
    *)        die 'Die Datei ist weder ein PNG- noch ein JPEG-Bild.' ;;
esac

# --- 2. Konfiguration, Anmeldung und Ausgabeordner prüfen (vor dem Upload) --
load_config "$CONFIG"
check_identity
mkdir -p -- "$OUTPUT_DIR" || die "Ausgabeordner konnte nicht angelegt werden: $OUTPUT_DIR"

# --- 3. Schlüssel festlegen -------------------------------------------------
# Eine Zufalls-ID pro Lauf macht jeden Upload eindeutig.
RUN_ID=$(tr -d - </proc/sys/kernel/random/uuid)
INPUT_KEY="uploads/$RUN_ID/$(basename "$IMAGE")"
# Die Lambda-Funktion berechnet denselben SHA-256-Hash (siehe lambda/index.js).
RESULT_KEY="results/$(printf '%s' "$INPUT_KEY" | sha256sum | cut -d' ' -f1).json"
echo "Lauf-ID: $RUN_ID"
echo "Eingabe: s3://$IN_BUCKET/$INPUT_KEY"
echo "Erwartetes Ergebnis: s3://$OUT_BUCKET/$RESULT_KEY"

# --- 4. Bild hochladen (löst die Lambda-Funktion aus) -----------------------
aws_must s3api put-object --bucket "$IN_BUCKET" --key "$INPUT_KEY" \
    --content-type "$CONTENT_TYPE" --body "$IMAGE"

# --- 5. Auf das Ergebnis warten (alle 3 Sekunden nachsehen) -----------------
DOWNLOAD="$TMP/result.json"
LOG_HINT="Lambda-Logs prüfen: aws logs tail /aws/lambda/$FUNCTION --since 15m --region $REGION"
END=$((SECONDS + TIMEOUT))
until aws_run s3api get-object --bucket "$OUT_BUCKET" --key "$RESULT_KEY" "$DOWNLOAD"; do
    # NoSuchKey heisst: Lambda ist noch nicht fertig. Alles andere ist ein echter Fehler.
    [[ $CODE == NoSuchKey ]] || die "$ERR"$'\n'"$LOG_HINT"
    (( SECONDS < END )) || die "Kein Ergebnis innert $TIMEOUT Sekunden."$'\n'"$LOG_HINT"
    sleep 3
done

# --- 6. Antwort prüfen, speichern und Treffer ausgeben ----------------------
# Pro erkannter Person eine Zeile. Fehlt die Trefferliste, bricht jq mit einem Fehler ab.
SUMMARY=$(jq -er '
    if (.CelebrityFaces | type) != "array" then error("Trefferliste fehlt")
    elif .CelebrityFaces == [] then "Analyse erfolgreich. Keine bekannten Persönlichkeiten erkannt."
    else .CelebrityFaces[] | "\(.Name) – MatchConfidence: \(.MatchConfidence)%"
    end' "$DOWNLOAD") || die "Ungültige Analyseantwort für Lauf $RUN_ID."
RESULT="$OUTPUT_DIR/$RUN_ID.json"
mv -- "$DOWNLOAD" "$RESULT" || die "Analyseantwort konnte nicht gespeichert werden: $RESULT"
echo "$SUMMARY"
echo "JSON-Datei: $RESULT"
