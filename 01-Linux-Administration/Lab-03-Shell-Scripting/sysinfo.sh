#!/usr/bin/env bash
set -Eeuo pipefail

root_available=$(df -hP / | awk 'NR == 2 {print $4}')
uptime_text=$(uptime -p 2>/dev/null || uptime)

printf '%s\n' '======================================'
printf '%s\n' '        SYSTEM INFORMATION REPORT     '
printf '%s\n' '======================================'
printf 'Current User   : %s\n' "$(id -un)"
printf 'Hostname       : %s\n' "$(hostname)"
printf 'Root Available : %s\n' "$root_available"
printf 'System Uptime  : %s\n' "$uptime_text"
printf '%s\n' '======================================'
