#!/usr/bin/env bash
set -euo pipefail

LAB_DIR="/home/lehaha12/devops-lab"
BACKUP_DIR="/home/lehaha12/backup/devops-lab"
RETENTION_COUNT=7
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
ARCHIVE_PATH="${BACKUP_DIR}/devops-lab_${TIMESTAMP}.tar.gz"

mkdir -p "${BACKUP_DIR}"

tar -czf "${ARCHIVE_PATH}" -C "$(dirname "${LAB_DIR}")" "$(basename "${LAB_DIR}")"

echo "[OK] Backup created: ${ARCHIVE_PATH}"

#
ls -1t "${BACKUP_DIR}"/devops-lab_*.tar.gz 2>/dev/null | tail -n +$((RETENTION_COUNT +1)) | xargs -r rm -f
