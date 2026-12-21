#!/bin/bash
# backup.sh - Makes a timestamped tar.gz backup of the site/ folder in ~/backups
# and keeps only the last 3 backups.
# Usage: ./backup.sh
# Exit codes: 0 ok, 1 site folder missing, 2 backup folder error, 3 tar failed

KEEP=3
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$(dirname "$SCRIPT_DIR")/site"
BACKUP_DIR="$HOME/backups"
STAMP=$(date '+%Y%m%d_%H%M%S')
FILE="$BACKUP_DIR/site-$STAMP.tar.gz"

# Check input
if [ ! -d "$SRC_DIR" ]; then
  echo "ERROR: website folder not found: $SRC_DIR" >&2
  exit 1
fi

if ! mkdir -p "$BACKUP_DIR"; then
  echo "ERROR: cannot create $BACKUP_DIR" >&2
  exit 2
fi

if ! tar -czf "$FILE" -C "$(dirname "$SRC_DIR")" site; then
  echo "ERROR: backup failed" >&2
  rm -f "$FILE"
  exit 3
fi
echo "Backup created: $FILE"

# Keep only the newest $KEEP backups
ls -1t "$BACKUP_DIR"/site-*.tar.gz | tail -n +$((KEEP + 1)) | xargs -r rm --

echo "Backups kept: $(ls -1 "$BACKUP_DIR"/site-*.tar.gz | wc -l)"
exit 0
