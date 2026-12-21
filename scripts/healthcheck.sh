#!/bin/bash
# healthcheck.sh - Reads the HTTP status code of /health.txt and logs the result.
# Usage: ./healthcheck.sh [URL]      (default: http://localhost/health.txt)
# Exit codes: 0 = status 200 (healthy), 1 = not healthy, 2 = bad input or curl missing

URL="${1:-http://localhost/health.txt}"
LOG_FILE="${HEALTH_LOG:-$HOME/healthcheck.log}"

# Check input
case "$URL" in
  http://*|https://*) ;;
  *) echo "ERROR: URL must start with http:// or https:// (got: $URL)" >&2; exit 2 ;;
esac

if ! command -v curl >/dev/null 2>&1; then
  echo "ERROR: curl is not installed" >&2
  exit 2
fi

CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$URL")
NOW=$(date '+%Y-%m-%d %H:%M:%S')

if [ "$CODE" = "200" ]; then
  echo "$NOW OK status=$CODE url=$URL" >> "$LOG_FILE"
  echo "Health check OK (HTTP $CODE)"
  exit 0
else
  echo "$NOW FAIL status=$CODE url=$URL" >> "$LOG_FILE"
  echo "ERROR: health check failed, HTTP status is $CODE (expected 200)" >&2
  exit 1
fi
