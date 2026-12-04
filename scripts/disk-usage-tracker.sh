#!/bin/bash
# Disk usage: CloudByte Solutions disk usage watch
# Author: Sebastian Stein
# Created: 2026-11-27
# Purpose: Returns the size used on disk for each department
# Usage: sudo bash disk-usage-tracker.sh

set -eo pipefail

# --- Sudo guard -----------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
    echo "Error: script.sh must be run as root."
    echo "Hint: sudo bash $0"
    exit 1
fi

# timestamp,engineering,marketing,operations,total
echo "$(date) Engineering:"
du -sbmh /shared/engineering | cut -f 1 
echo "$(date) Marketing:"
du -sbmh /shared/marketing | cut -f 1  
echo "$(date) Operations:"
du -sbmh /shared/operations | cut -f 1 