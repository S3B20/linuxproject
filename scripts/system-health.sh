#!/bin/bash
# system-health.sh: snapshot CloudByte server health into a timestamped report.
# Author:  Sebastian Stein
# Created: 2026-12-03
# Purpose: Capture uptime/load, memory, disk, the top processes, service status,
#          and logged-in users; format with printf; write to /logs/health-reports/
#          and print it. (Alerts and archiving added in later steps.)
# Usage:   sudo bash system-health.sh

set -eo pipefail

# --- Sudo guard -----------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
    echo "Error: system-health.sh must be run as root (it writes to /logs)."
    echo "Hint: sudo bash $0"
    exit 1
fi

REPORT_DIR="/logs/health-reports"
ARCHIVE_DIR="$REPORT_DIR/archive"
mkdir -p "$ARCHIVE_DIR"
REPORT="$REPORT_DIR/health-$(date +%F_%H-%M-%S).txt"
SERVICES="crond sshd"
DISK_THRESHOLD=80

{
    printf '%s\n' "--- Uptime ---"
    uptime
    printf '\n'

    printf '%s\n' "--- Disk ---"
    disk_use=$(df --output=pcent / | tail -1 | tr -d ' %')
    if (( disk_use > DISK_THRESHOLD )); then
        printf '%s\n' "OVER THRESHOLD ($disk_use%)"
    else
        printf '%s\n' "Normal ($disk_use%)"
    fi
    printf '\n'

    printf '%s\n' "--- Services ---"
    for svc in $SERVICES; do
        if ! systemctl is-active --quiet "$svc"; then
            printf '%s\n' "Service $svc is down."
        else
            printf '%s\n' "Service $svc is running."
        fi
    done
    printf '\n'

    printf '%s\n' "--- Processes ---"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
    printf '\n'

    printf '%s\n' "--- Zombies ---"
    zombies=$(ps -eo stat= | grep -c '^Z' || true)
    printf 'Zombie processes count: %s\n' "$zombies"
    printf '\n'

    printf '%s\n' "--- ALERTS ---"
    if [[ disk_use -gt DISK_THRESHOLD ]]; then
        printf 'ALERT: Disk usage is over %d%% (Current: %s%%)\n' "$DISK_THRESHOLD" "$disk_use"
    fi
    if [[ zombies -gt 0 ]]; then
        printf 'ALERT: Found %s zombie process(es)\n' "$zombies"
    fi
    for svc in $SERVICES; do
        if ! systemctl is-active --quiet "$svc"; then
            printf 'ALERT: Service %s is down\n' "$svc"
        fi
    done

    if [[ "$disk_use" -gt "$DISK_THRESHOLD" ]] || [[ "$zombies" -gt 0 ]] || ! systemctl is-active --quiet "$svc"; then
        printf '%s\n' "Fix it."
    else
        printf '%s\n' "All clear."
    fi


} | tee -a "$REPORT"

echo ""
echo "Report saved in $REPORT"

# --- Archive reports older than a week ------------------------------------
find "$REPORT_DIR" -maxdepth 1 -name 'health-*.txt' -mtime +7 -exec mv {} "$ARCHIVE_DIR"/ \;