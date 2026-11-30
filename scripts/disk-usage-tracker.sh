#!/bin/bash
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