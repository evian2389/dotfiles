#!/usr/bin/env bash
set -euo pipefail

index="${BTMGMT_INDEX:-0}"
action="${1:-toggle}"

usage() {
    printf 'Usage: %s [status|watch|pc|toggle]\n' "$0"
}

if [[ "$action" == --help || "$action" == -h ]]; then
    usage
    exit 0
fi

read_class() {
    btmgmt --index "$index" info |
        sed -n 's/.*class \(0x[[:xdigit:]]*\).*/\1/p' |
        head -n 1
}

class_name() {
    case "$1:$2" in
        1:3) printf 'PC (laptop)' ;;
        7:1) printf 'Wearable (wrist watch)' ;;
        *)   printf 'other device class' ;;
    esac
}

current_hex="$(read_class)"
if [[ ! "$current_hex" =~ ^0x[[:xdigit:]]+$ ]]; then
    printf 'Could not read the Bluetooth device class for hci%s.\n' "$index" >&2
    exit 1
fi

current_value=$((16#${current_hex#0x}))
current_major=$(((current_value >> 8) & 0x1f))
current_minor=$(((current_value >> 2) & 0x3f))

if [[ "$action" == status ]]; then
    printf 'hci%s: %s (Class %s)\n' "$index" \
        "$(class_name "$current_major" "$current_minor")" "$current_hex"
    exit 0
fi

case "$action" in
    watch)
        target_major=7
        target_minor=4
        ;;
    pc)
        target_major=1
        target_minor=12
        ;;
    toggle)
        if (( current_major == 7 && current_minor == 1 )); then
            target_major=1
            target_minor=12
        else
            target_major=7
            target_minor=4
        fi
        ;;
    *)
        usage >&2
        exit 2
        ;;
esac

if (( EUID == 0 )); then
    btmgmt --index "$index" class "$target_major" "$target_minor"
else
    sudo btmgmt --index "$index" class "$target_major" "$target_minor"
fi

updated_hex="$(read_class)"
if [[ ! "$updated_hex" =~ ^0x[[:xdigit:]]+$ ]]; then
    printf 'Class change command returned, but the updated class could not be read.\n' >&2
    exit 1
fi

updated_value=$((16#${updated_hex#0x}))
updated_major=$(((updated_value >> 8) & 0x1f))
updated_minor=$(((updated_value >> 2) & 0x3f))
expected_minor=$((target_minor >> 2))
if (( updated_major != target_major || updated_minor != expected_minor )); then
    printf 'Class change did not take effect; current class is %s.\n' "$updated_hex" >&2
    exit 1
fi

printf 'hci%s: %s (Class %s)\n' "$index" \
    "$(class_name "$updated_major" "$updated_minor")" "$updated_hex"
