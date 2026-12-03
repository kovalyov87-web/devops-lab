#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/devops-lab"
BACKUP_DIR="$HOME/backup"
TIMESTAMP="$(date -u +%Y%m%d_%H%M%S)"
ARCHIVE_NAME="devops-lab_${TIMESTAMP}.tar.gz"

mkdir -p "$BACKUP_DIR"

tar -czf "${BACKUP_DIR}/${ARCHIVE_NAME}" \
 --exclude='.git' \
 --exclude='*.log' \
 -C "$HOME" "$(basename "$PROJECT_DIR")"

find "$BACKUP_DIR" -name "devops-lab_*.tar.gz" -mtime +7 -delete

echo "[OK] Backup created: ${BACKUP_DIR}/${ARCHIVE_NAME}"
