#!/bin/bash
# Usage: bash timeline.sh clean_log.csv

if [ "$#" -ne 1 ]; then
    echo "Usage: bash timeline.sh clean_log.csv" >&2
    exit 1
fi

CLEAN_LOG=$1

# The cleaned log keeps the timestamp as the first comma-separated field, so
# we can read that field and take the hour characters directly.
awk -F',' '
    function trim(value) {
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
        return value
    }
    /Failed password/ {
        timestamp = trim($1)
        hour = substr(timestamp, 12, 2)
        if (hour ~ /^[0-9][0-9]$/) {
            attempts[hour]++
        }
    }
    END {
        for (hour in attempts) {
            printf "%s %d\n", hour, attempts[hour]
        }
    }
' "$CLEAN_LOG" | sort | while read -r hour count; do
    printf "Hour %s: %s failed attempts\n" "$hour" "$count"
done
