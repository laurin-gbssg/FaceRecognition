#!/usr/bin/env bash
# Installiert beide Buckets, Lambda und Trigger im angegebenen Lab-Konto.
#
# Erstellt mit Codex am 09.12.2026, mit Claude nach Bash übertragen.
# CloudFormation-Quellen siehe docs/architektur.md.

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

USAGE="usage: $(basename "$0") [-h] [--config CONFIG]"

# Erstellt beim ersten Start eine lokale Konfiguration für die LabRole.
create_lab_config() {
    local example="$ROOT/config/project.example.json" region role prefix
    region=$(jq -r '.region' "$example") || die "$example enthält kein gültiges JSON."
    aws_init "$region"
    if ! aws_run iam get-role --role-name LabRole; then
        if in_list "$AWS_CODE" AccessDenied AccessDeniedException NoSuchEntity; then
            die "$AWS_ERR"$'\n''Tragt die Rolle manuell in config/project.local.json ein. Siehe README.md.'
        fi
        die "$AWS_ERR"
    fi
    role=$(jq -r '.Role.Arn' <<<"$AWS_OUT")
    # Die Rollen-ARN enthält das Konto. So verwendet ein frischer Klon im
    # selben Lab dieselben Namen, ohne die Kontonummer im Namen offenzulegen.
    prefix="gbs-fr-$(sha256_hex "$role" | cut -c1-12)"
    # Erst die fertige Datei verlinken. Ein gleichzeitiger Init oder eine
    # vorhandene manuelle Konfiguration behält dadurch seine Einstellungen.
    local temp draft
    temp=$(mktemp -d "$(dirname "$DEFAULT_CONFIG")/.init-XXXXXXXX") || die 'Temporäres Verzeichnis nicht erstellbar.'
    CLEANUP_DIRS+=("$temp")
    draft="$temp/$(basename "$DEFAULT_CONFIG")"
    jq --arg role "$role" --arg prefix "$prefix" '
        .lambda_role_arn = $role
        | .stack_name = $prefix
        | .function_name = ($prefix + "-analyse")
        | .in_bucket = ($prefix + "-in")
        | .out_bucket = ($prefix + "-out")' "$example" >"$draft" || die "Entwurf $draft nicht schreibbar."
    local linked=0
    ln -- "$draft" "$DEFAULT_CONFIG" 2>/dev/null && linked=1
    rm -rf -- "$temp"
    if (( linked )); then
        echo 'Lokale Konfiguration erstellt: config/project.local.json'
    elif [[ ! -e $DEFAULT_CONFIG ]]; then
        die "Konfiguration $DEFAULT_CONFIG nicht erstellbar."
    fi
}

# Setzt den Lambda-Code in die Vorlage ein und schreibt sie nach $1.
render_template() {
    local path=$1 size
    jq -cj --rawfile code "$ROOT/lambda/index.js" \
        '.Resources.AnalyseFunction.Properties.Code.ZipFile = $code' \
        "$ROOT/infra/stack.json" >"$path" || die 'CloudFormation-Vorlage nicht erstellbar.'
    size=$(wc -c <"$path")
    (( size <= 51200 )) || die 'CloudFormation-Vorlage überschreitet 51 200 Bytes für TemplateBody.'
}

# wait_for_stack STACK_ID TOKEN ZIELSTATUS – Ergebnis in STACK_JSON.
wait_for_stack() {
    local stack_id=$1 token=$2 final_status=$3
    local deadline=$((SECONDS + 900)) previous='' event status reason
    while (( SECONDS < deadline )); do
        # Der Token grenzt das aktuelle Update von alten Erfolgsmeldungen ab.
        aws_must cloudformation describe-stack-events --stack-name "$stack_id" --no-paginate
        event=$(jq -c --arg token "$token" --arg id "$stack_id" '
            first(.StackEvents[] | select(.ClientRequestToken == $token and .PhysicalResourceId == $id
                  and .ResourceType == "AWS::CloudFormation::Stack")) // empty' <<<"$AWS_OUT")
        if [[ -n $event ]]; then
            status=$(jq -r '.ResourceStatus' <<<"$event")
            if [[ $status != "$previous" ]]; then
                echo "Stack-Status: $status"
                previous=$status
            fi
            if [[ $status == "$final_status" ]]; then
                aws_stack "$stack_id"
                [[ $(jq -r '.StackStatus' <<<"$STACK_JSON") == "$final_status" ]] && return 0
            elif [[ $status != *_IN_PROGRESS ]]; then
                reason=$(jq -r '.ResourceStatusReason // "siehe Stack-Ereignisse"' <<<"$event")
                die "CloudFormation meldet $status: $reason"
            fi
        fi
        sleep 5
    done
    die 'CloudFormation nach 15 Minuten noch nicht fertig. Stack-Ereignisse prüfen.'
}

check_free_buckets() {
    # Vor einer Neuanlage darf auch ein gleichnamiger Bucket im eigenen Konto
    # nicht übernommen werden. Ein 403 kann ein fremder Bucket sein.
    local name
    for name in "$CFG_in_bucket" "$CFG_out_bucket"; do
        if aws_run s3api head-bucket --bucket "$name" --expected-bucket-owner "$ACCOUNT"; then
            die "Bucket $name existiert bereits ausserhalb dieses Stacks. Wählt einen freien Namen."
        fi
        in_list "$AWS_CODE" 404 NotFound NoSuchBucket ||
            die "Bucketname $name nicht als frei prüfbar: $AWS_ERR"
    done
}

# Erstellt oder aktualisiert den Stack. Ergebnis in STACK_JSON.
install() {
    local name=$CFG_stack_name status='' i field variable
    local parameters='[]'
    for i in "${!PARAMETER_KEYS[@]}"; do
        variable="CFG_${PARAMETER_FIELDS[i]}"
        parameters=$(jq -c --arg k "${PARAMETER_KEYS[i]}" --arg v "${!variable}" \
            '. + [{ParameterKey: $k, ParameterValue: $v}]' <<<"$parameters")
    done

    aws_stack "$name" allow_missing
    local existing=$STACK_JSON
    if [[ -n $existing ]]; then
        status=$(jq -r '.StackStatus' <<<"$existing")
        in_list "$status" "${STACK_READY[@]}" CREATE_FAILED UPDATE_FAILED ||
            die "Stack $name ist in Status $status. Prüft zuerst seine Stack-Ereignisse."
        for field in InBucketName OutBucketName FunctionName; do
            if ! jq -e --arg k "$field" --argjson new "$parameters" '
                    ([.Parameters[] | select(.ParameterKey == $k) | .ParameterValue][0])
                    == ($new[] | select(.ParameterKey == $k) | .ParameterValue)' <<<"$existing" >/dev/null; then
                die 'Für andere Komponentennamen braucht es eine separate Konfiguration mit neuem Stacknamen.'
            fi
        done
    else
        check_free_buckets
    fi

    local temp template_path token operation target
    temp=$(mktemp -d "${TMPDIR:-/tmp}/face-recognition-XXXXXXXX") || die 'Temporäres Verzeichnis nicht erstellbar.'
    CLEANUP_DIRS+=("$temp")
    template_path="$temp/stack.json"
    render_template "$template_path"
    token=$(new_run_id)
    local -a arguments=(
        --stack-name "$( [[ -n $existing ]] && jq -r '.StackId' <<<"$existing" || printf '%s' "$name")"
        --template-body "file://$template_path" --disable-rollback
        --client-request-token "$token"
        --parameters "$parameters"
    )
    if [[ -n $existing ]]; then
        operation=update-stack
        target=UPDATE_COMPLETE
    else
        arguments+=(--tags "Key=Project,Value=$STACK_TAG")
        operation=create-stack
        target=CREATE_COMPLETE
    fi
    if ! aws_run cloudformation "$operation" "${arguments[@]}"; then
        if [[ -n $existing ]] && in_list "$status" "${STACK_READY[@]}" &&
           [[ $AWS_CODE == ValidationError && $AWS_ERR == *'No updates are to be performed.'* ]]; then
            echo 'Stack entspricht bereits der Konfiguration.'
            STACK_JSON=$existing
            return 0
        fi
        die "$AWS_ERR"
    fi
    wait_for_stack "$(jq -r '.StackId' <<<"$AWS_OUT")" "$token" "$target"
}

main() {
    local config=$DEFAULT_CONFIG
    while (( $# )); do
        case $1 in
            -h|--help)
                printf '%s\n\nInstalliert beide Buckets, Lambda und Trigger im angegebenen Lab-Konto.\n\noptions:\n  -h, --help       show this help message and exit\n  --config CONFIG\n' "$USAGE"
                exit 0 ;;
            --config)
                (( $# >= 2 )) || usage_error 'argument --config: expected one argument'
                config=$2
                shift 2 ;;
            --config=*)
                config=${1#--config=}
                shift ;;
            *)
                usage_error "unrecognized arguments: $*" ;;
        esac
    done
    require_tools

    if [[ ! -e $config && $config == "$DEFAULT_CONFIG" ]]; then
        create_lab_config
    fi
    load_config "$config"
    aws_init "$CFG_region"
    aws_identity
    echo "AWS-Identität geprüft, Zielregion: $CFG_region"

    DIE_HINT="Bei einem fehlgeschlagenen Stack-Vorgang die AWS-Ursache hier prüfen:"$'\n'
    DIE_HINT+=$(diagnostic_command cloudformation describe-stack-events \
        --stack-name "$CFG_stack_name" --max-items 15)
    install
    DIE_HINT=''

    echo "Stack: $(jq -r '.StackName' <<<"$STACK_JSON") ($(jq -r '.StackStatus' <<<"$STACK_JSON"))"
    jq -r '.Outputs // [] | .[] | "\(.OutputKey): \(.OutputValue)"' <<<"$STACK_JSON"
}

main "$@"
