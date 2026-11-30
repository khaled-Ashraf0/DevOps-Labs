#!/usr/bin/env bash
set -o pipefail

LOG_FILE="/var/log/disk_health.log"
CURRENT_TIME="$(date '+%Y-%m-%d %H:%M:%S')"
THRESHOLD=80

check_disk_space() {
    local usage

    if ! usage="$(df -P / | awk 'NR == 2 { gsub(/%/, "", $5); print $5 }')"; then
        printf '[%s] ERROR: Unable to read disk usage for the root filesystem.\n' "$CURRENT_TIME" >&2
        return 1
    fi

    if [[ ! "$usage" =~ ^[0-9]+$ ]]; then
        printf '[%s] ERROR: Invalid disk usage value returned by df: %s\n' "$CURRENT_TIME" "$usage" >&2
        return 1
    fi

    if (( usage > THRESHOLD )); then
        printf '[%s] High Disk Usage Warning: Root filesystem usage is %s%% (threshold: %s%%).\n' \
            "$CURRENT_TIME" "$usage" "$THRESHOLD"
    else
        printf '[%s] Disk Usage Normal: Root filesystem usage is %s%% (threshold: %s%%).\n' \
            "$CURRENT_TIME" "$usage" "$THRESHOLD"
    fi
}

if (( EUID != 0 )); then
    printf 'Error: run this script as root (for example: sudo %s).\n' "$0" >&2
    exit 1
fi

# Append both standard output and standard error to the requested log file.
check_disk_space >> "$LOG_FILE" 2>> "$LOG_FILE"
