#!/bin/bash
# Usage: bash sanitize.sh auth.log

if [ "$#" -ne 1 ]; then
    echo "Usage: bash sanitize.sh auth.log" >&2
    exit 1
fi

LOG_FILE=$1
OUTPUT_FILE="clean_log.csv"

# The sed script handles all required cleanup in one pass:
# 1. Drop corrupted lines.
# 2. Mask privileged usernames even if spaces appear around '='.
# 3. Convert every pipe delimiter into a comma.
sed -E '
    /\[CORRUPT-DATA\]/d
    s/(user[[:space:]]*=[[:space:]]*)root/\1SYS_ADMIN/g
    s/(user[[:space:]]*=[[:space:]]*)admin/\1SYS_ADMIN/g
    s/\|/,/g
' "$LOG_FILE" > "$OUTPUT_FILE"

echo "Sanitization complete. Output saved to $OUTPUT_FILE"
