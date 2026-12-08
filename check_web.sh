#!/usr/bin/env bash
set -euo pipefail

LAB_DIR="/home/lehaha12/devops-lab"
CONTAINER_NAME="custom-nginx"
PORT="8082"

if [ -f "${LAB_DIR}/.env" ]; then
 set -a
 . "${LAB_DIR}/.env"
 set +a
fi

PORT="${HOST_PORT:-8082}"

echo "=== $(date) ==="

if [ -z "$(docker ps --filter "name=^/${CONTAINER_NAME}$" --quiet)" ]; then
 echo "[ALERT] Container ${CONTAINER_NAME} is not running"
 docker logs --tail 10 "${CONTAINER_NAME}" 2>/dev/null || true
 exit 1
fi

BODY=$(curl -fsS -m 5 -w "\n%{http_code}" "http://localhost:${PORT}/")
CODE=$(printf '%s\n' "$BODY" | tail -n1)
HTML=$(printf '%s\n' "$BODY" | sed '$d')

echo "Port ${PORT} HTTP status: ${CODE}"

if [ "$CODE" != "200" ]; then
 echo "[ALERT] Port ${PORT} is not returning 200"
 exit 1
fi

if ! printf '%s' "$HTML" | grep -qi "devops\|nginx"; then
 echo "[ALERT] Unexpected response body on port ${PORT}"
 exit 1
fi

echo "[OK] Service is healthy"
