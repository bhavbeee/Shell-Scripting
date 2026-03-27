#!/bin/bash
# Usage: bash report.sh clean_log.csv

if [ "$#" -ne 1 ]; then
    echo "Usage: bash report.sh clean_log.csv" >&2
    exit 1
fi

CLEAN_LOG=$1

echo "Target Port Analysis"
echo "--------------------"

# AWK extracts the failed-attempt port field even when spaces surround '='.
# Sorting by count (descending) matches the expected dashboard ordering.
awk -F',' '
    function trim(value) {
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
        return value
    }
    function squash_spaces(value) {
        gsub(/[[:space:]]/, "", value)
        return value
    }
    /Failed password/ {
        for (i = 1; i <= NF; i++) {
            field = trim($i)
            if (field ~ /^port[[:space:]]*=/) {
                sub(/^port[[:space:]]*=[[:space:]]*/, "", field)
                port = squash_spaces(field)
                if (port != "") {
                    attempts[port]++
                }
                break
            }
        }
    }
    END {
        for (port in attempts) {
            printf "%d %s\n", attempts[port], port
        }
    }
' "$CLEAN_LOG" | sort -k1,1nr -k2,2n | while read -r count port; do
    printf "Port %s : %s attempts\n" "$port" "$count"
done
