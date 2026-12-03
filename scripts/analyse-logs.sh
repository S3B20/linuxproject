#!/bin/bash
# analyse-logs.sh: log analyser for CloudByte application log files.
# Author:  Sebastian Stein
# Created: 2026-12-02
# Purpose: Creates a report file from defined log file, change paths if needed
# Usage:   sudo bash analyse-logs.sh

set -eo pipefail

# --- Sudo guard -----------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
    echo "Error: must be run as root (reads to /logs)."
    echo "Hint: sudo bash $0"
    exit 1
fi

# --- Config ---------------------------------------------------------------
LOG=/logs/cloudbyte-app.log
REPORT=/logs/reports/
# --- OUTPUTS ---------------------------------------------------------------
{
echo "===COUNTS BY SERVERITY==="
awk '{ print $3 }' "$LOG" | sort | uniq -c | sort -rn
echo "============"

echo ""
echo "===BUSY HOUR==="
echo "COUNTS|HOUR OF DAY"
awk '{ print $2 }' "$LOG" | cut -c1-2 | sort | uniq -c | sort -rn | head -1
echo "============"

echo ""
echo "===CRITICAL EVENTS==="
grep '\[CRITICAL\]' "$LOG"
echo "============"


}| tee -a "$REPORT"/log-analysis-$(date +%F_%k-%M-%S).txt

echo ""
echo "Report saved in $REPORT"
