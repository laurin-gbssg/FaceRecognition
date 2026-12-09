#!/usr/bin/env bash
# Lädt ein Bild hoch und prüft die genau diesem S3-Upload zugehörige Antwort.
#
# Erstellt mit Codex am 09.12.2026, mit Claude nach Bash übertragen.
# Quellen und Projektbeiträge siehe docs/.

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

USAGE="usage: $(basename "$0") [-h] [--config CONFIG] [--timeout TIMEOUT] [--output-dir OUTPUT_DIR] [image]"

# Bestimmt den Content-Type anhand der Dateisignatur. Ergebnis in CONTENT_TYPE.
image_type() {
    local path=$1 marker
    [[ -f $path ]] || die "Bilddatei fehlt: $path"
    marker=$(od -An -N8 -tx1 -- "$path" | tr -d ' \n') || die "Bilddatei nicht lesbar: $path"
    if [[ $marker == 89504e470d0a1a0a ]]; then
        CONTENT_TYPE='image/png'
    elif [[ $marker == ffd8ff* ]]; then
        CONTENT_TYPE='image/jpeg'
    else
        die 'Die Datei beginnt weder mit einer PNG- noch mit einer JPEG-Signatur.'
    fi
}

# wait_for_result BUCKET KEY ZIELDATEI TIMEOUT
# Rückgabe 1 mit Meldung in WAIT_ERR, wenn kein Ergebnis ankommt.
wait_for_result() {
    local bucket=$1 key=$2 path=$3 limit=$4
    local deadline=$((SECONDS + limit)) remaining
    while (( (remaining = deadline - SECONDS) > 0 )); do
        if aws_run --timeout "$remaining" s3api get-object --bucket "$bucket" --key "$key" \
                --expected-bucket-owner "$ACCOUNT" "$path"; then
            return 0
        fi
        if [[ $AWS_CODE != NoSuchKey ]]; then
            WAIT_ERR=$AWS_ERR
            return 1
        fi
        remaining=$((deadline - SECONDS))
        (( remaining > 0 )) && sleep $(( remaining < 3 ? remaining : 3 ))
    done
    WAIT_ERR="Kein Ergebnis innert $limit Sekunden: s3://$bucket/$key"
    return 1
}

# Prüft das Ergebnis-JSON und gibt die Treffer aus.
validate_result() {
    local path=$1 verdict
    verdict=$(jq -r '
        if type != "object" or (.CelebrityFaces | type) != "array"
           or (.UnrecognizedFaces | type) != "array" then "lists"
        elif any(.UnrecognizedFaces[]; type != "object") then "unrecognized"
        else first(.CelebrityFaces[]
                   | if type != "object" then "celebrity"
                     elif (.Name | type) != "string" or (.Name | test("^\\s*$"))
                          or (.MatchConfidence | type) != "number"
                          or (.MatchConfidence < 0 or .MatchConfidence > 100) then "match"
                     else empty end) // "ok"
        end' "$path" 2>/dev/null) || die "Ergebnisdatei enthält kein gültiges JSON: $path"
    case $verdict in
        ok) ;;
        lists) die 'Das JSON enthält keine gültigen Ergebnislisten von RecognizeCelebrities.' ;;
        unrecognized) die 'Ungültiger Eintrag in UnrecognizedFaces.' ;;
        celebrity) die 'Ungültiger Eintrag in CelebrityFaces.' ;;
        *) die 'Ungültiger Name oder MatchConfidence in CelebrityFaces.' ;;
    esac
}

main() {
    local image="$ROOT/testbilder/jeff-bezos.jpg" image_set=0
    local config=$DEFAULT_CONFIG timeout=180 output_dir="$ROOT/results"
    while (( $# )); do
        case $1 in
            -h|--help)
                printf '%s\n\nLädt ein Bild hoch und prüft die genau diesem S3-Upload zugehörige Antwort.\n\npositional arguments:\n  image                    Bilddatei (Standard: testbilder/jeff-bezos.jpg)\n\noptions:\n  -h, --help               show this help message and exit\n  --config CONFIG\n  --timeout TIMEOUT        Wartezeit auf die JSON-Datei in Sekunden\n  --output-dir OUTPUT_DIR\n' "$USAGE"
                exit 0 ;;
            --config|--timeout|--output-dir)
                (( $# >= 2 )) || usage_error "argument $1: expected one argument"
                case $1 in
                    --config) config=$2 ;;
                    --timeout) timeout=$2 ;;
                    --output-dir) output_dir=$2 ;;
                esac
                shift 2 ;;
            --config=*) config=${1#*=}; shift ;;
            --timeout=*) timeout=${1#*=}; shift ;;
            --output-dir=*) output_dir=${1#*=}; shift ;;
            --) shift; (( $# )) && { image=$1; image_set=1; shift; } ;;
            -?*) usage_error "unrecognized arguments: $1" ;;
            *)
                (( image_set )) && usage_error "unrecognized arguments: $1"
                image=$1
                image_set=1
                shift ;;
        esac
    done
    (( $# == 0 )) || usage_error "unrecognized arguments: $*"
    [[ $timeout =~ ^[[:space:]]*[+-]?[0-9]+[[:space:]]*$ ]] ||
        usage_error "argument --timeout: invalid int value: '$timeout'"
    timeout=${timeout//[[:space:]+]/}
    if [[ $timeout == -* ]]; then
        timeout=$(( -10#${timeout#-} ))
    else
        timeout=$(( 10#$timeout ))
    fi
    (( timeout >= 1 )) || die '--timeout braucht einen positiven Sekundenwert.'
    require_tools

    image_type "$image"
    load_config "$config"
    aws_init "$CFG_region"
    aws_identity
    local in_bucket=$CFG_in_bucket out_bucket=$CFG_out_bucket
    aws_stack "$CFG_stack_name"
    local expected stack_status stack_role
    expected=$(jq -nc --arg in "$in_bucket" --arg out "$out_bucket" --arg fn "$CFG_function_name" \
        --arg rt "$CFG_runtime" '{InBucketName: $in, OutBucketName: $out, FunctionName: $fn, Runtime: $rt}')
    stack_status=$(jq -r '.StackStatus' <<<"$STACK_JSON")
    stack_role=$(jq -r '[.Parameters // [] | .[] | select(.ParameterKey == "LambdaRoleArn")
                        | .ParameterValue][0] // ""' <<<"$STACK_JSON")
    if ! in_list "$stack_status" "${STACK_READY[@]}" ||
       ! jq -e --argjson expected "$expected" '. == $expected' <<<"$(stack_outputs "$STACK_JSON")" >/dev/null ||
       [[ $stack_role != "$CFG_lambda_role_arn" ]]; then
        die 'Stack passt nicht zum aktuellen Init-Skript oder zur Konfiguration. Init erneut ausführen.'
    fi

    local run_id input_key result_key
    run_id=$(new_run_id)
    input_key="uploads/$run_id/$(basename -- "$image")"
    local byte_length
    byte_length=$(LC_ALL=C; printf '%s' "${#input_key}")
    (( byte_length <= 1024 )) ||
        die 'Der S3-Schlüssel ist länger als 1024 Bytes. Verwendet einen kürzeren Dateinamen.'
    result_key="results/$(sha256_hex "$input_key").json"
    printf 'Lauf-ID: %s\nEingabe: s3://%s/%s\n' "$run_id" "$in_bucket" "$input_key"
    mkdir -p -- "$output_dir" || die "Ausgabeverzeichnis nicht erstellbar: $output_dir"
    echo "Erwartetes Ergebnis: s3://$out_bucket/$result_key"
    aws_must s3api put-object --bucket "$in_bucket" --key "$input_key" \
        --expected-bucket-owner "$ACCOUNT" --if-none-match '*' \
        --content-type "$CONTENT_TYPE" --body "$(realpath -- "$image")"

    local log_group="/aws/lambda/$CFG_function_name"
    local destination="$output_dir/$run_id.json" temp download
    temp=$(mktemp -d "$output_dir/download-XXXXXXXX") || die "Temporäres Verzeichnis in $output_dir nicht erstellbar."
    CLEANUP_DIRS+=("$temp")
    download="$temp/result.json"
    if ! wait_for_result "$out_bucket" "$result_key" "$download" "$timeout"; then
        die "$WAIT_ERR"$'\n'"Lambda-Logs für diesen Upload prüfen: $(diagnostic_command logs tail "$log_group" --since 15m)"
    fi
    validate_result "$download"
    mv -f -- "$download" "$destination" || die "Ergebnis nicht nach $destination verschiebbar."

    if jq -e '.CelebrityFaces | length == 0' "$destination" >/dev/null; then
        echo 'Analyse erfolgreich. Keine bekannten Persönlichkeiten erkannt.'
    else
        jq -r '.CelebrityFaces[] | "\(.Name) – MatchConfidence: \(.MatchConfidence)%"' "$destination"
    fi
    echo "JSON-Datei: $(realpath -- "$destination")"
}

main "$@"
