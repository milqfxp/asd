#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="${1:-./backups}"
DATA_DIR="${2:-./data}"
STAMP="$(date +%F_%H-%M-%S)"
OUT="${BACKUP_DIR}/nas-ai-backup-${STAMP}.tar.gz"

mkdir -p "$BACKUP_DIR"

tar -czf "$OUT" "$DATA_DIR" ./frigate ./mosquitto ./homepage ./.env 2>/dev/null || tar -czf "$OUT" "$DATA_DIR" ./frigate ./mosquitto ./homepage

echo "Backup zapisany: $OUT"
